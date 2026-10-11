import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:sqflite/sqflite.dart';

import 'local/db.dart';
import 'local/note.dart';
import 'repositories/note_repository.dart';

class OfflineException implements Exception {
  const OfflineException();

  @override
  String toString() => 'Mode offline aktif';
}

/// Sisi "server" catatan. Codelab belum punya backend tulis, jadi
/// [HttpNotesRemote] mengirim ke JSONPlaceholder (menjawab 201 tanpa
/// menyimpan). Yang diuji adalah mekanisme antrean, bukan servernya.
abstract interface class NotesRemote {
  Future<void> push(Note note);
}

class HttpNotesRemote implements NotesRemote {
  HttpNotesRemote(this._dio);
  final Dio _dio;

  @override
  Future<void> push(Note note) async {
    await _dio.post<Object?>(
      '/posts',
      data: {
        'title': note.title,
        'body': note.body,
        'userId': 1,
        'clientId': note.id,
        'updatedAt': note.updatedAt.toIso8601String(),
      },
    );
  }
}

class SyncResult {
  const SyncResult({required this.sent, required this.stillDirty});
  final int sent;
  final int stillDirty;
}

/// Mengirim catatan dirty satu per satu (urut `updated_at`).
///
/// Aturan konflik: last-write-wins berdasarkan `updated_at`. Di sisi klien,
/// catatan hanya ditandai bersih jika `updated_at` lokal masih sama dengan
/// versi yang dikirim, sehingga edit selama upload tidak hilang.
Future<SyncResult> syncNotes(
  NoteRepository repo,
  NotesRemote remote, {
  bool forceOffline = false,
}) async {
  if (forceOffline) throw const OfflineException();
  final queue = await repo.dirtyNotes();
  var sent = 0;
  for (final note in queue) {
    await remote.push(note);
    if (await repo.markSynced(note)) sent++;
  }
  return SyncResult(sent: sent, stillDirty: await repo.countDirty());
}

class CachedPost {
  const CachedPost({required this.id, required this.title, required this.body});

  factory CachedPost.fromJson(Map<String, dynamic> json) => CachedPost(
    id: (json['id'] as num?)?.toInt() ?? 0,
    title: json['title'] as String? ?? '',
    body: json['body'] as String? ?? '',
  );

  final int id;
  final String title;
  final String body;

  Map<String, Object?> toJson() => {'id': id, 'title': title, 'body': body};
}

class PostsSnapshot {
  const PostsSnapshot({required this.posts, required this.cachedAt});
  final List<CachedPost> posts;
  final DateTime? cachedAt;
}

/// Cache-first untuk data bacaan (endpoint Minggu 4).
class PostsCache {
  PostsCache(this._dio, {Future<Database> Function()? openDb})
    : _openDb = openDb ?? openNotesDb;

  final Dio _dio;
  final Future<Database> Function() _openDb;

  Future<PostsSnapshot> readCachedPosts() async {
    final db = await _openDb();
    final rows = await db.query('cached_posts', orderBy: 'id ASC');
    final posts = [
      for (final row in rows)
        CachedPost.fromJson(
          jsonDecode(row['payload'] as String) as Map<String, dynamic>,
        ),
    ];
    final cachedAt = rows.isEmpty
        ? null
        : DateTime.tryParse(rows.first['cached_at'] as String? ?? '');
    return PostsSnapshot(posts: posts, cachedAt: cachedAt);
  }

  /// Ambil dari jaringan lalu simpan. Melempar error jika gagal; pemanggil
  /// tetap memegang cache lama.
  Future<PostsSnapshot> refreshFromNetwork() async {
    final response = await _dio.get<Object?>(
      '/posts',
      queryParameters: {'_limit': 20},
    );
    final data = response.data;
    if (data is! List) throw const FormatException('Respons bukan array');
    final posts = data
        .whereType<Map<String, dynamic>>()
        .map(CachedPost.fromJson)
        .toList();
    final now = DateTime.now();
    final db = await _openDb();
    await db.transaction((txn) async {
      await txn.delete('cached_posts');
      for (final post in posts) {
        await txn.insert('cached_posts', {
          'id': post.id,
          'payload': jsonEncode(post.toJson()),
          'cached_at': now.toIso8601String(),
        });
      }
    });
    return PostsSnapshot(posts: posts, cachedAt: now);
  }
}
