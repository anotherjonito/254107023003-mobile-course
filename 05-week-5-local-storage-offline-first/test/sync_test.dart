import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_notes/data/local/note.dart';
import 'package:offline_notes/data/repositories/note_repository.dart';
import 'package:offline_notes/data/sync.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/memory_db.dart';

class FakeRemote implements NotesRemote {
  FakeRemote({this.failAfter, this.onPush});

  /// Gagal (seperti koneksi putus) setelah sejumlah push berhasil.
  final int? failAfter;
  final Future<void> Function(Note note)? onPush;
  final pushed = <String>[];

  @override
  Future<void> push(Note note) async {
    if (failAfter != null && pushed.length >= failAfter!) {
      throw DioException(
        requestOptions: RequestOptions(path: '/posts'),
        type: DioExceptionType.connectionError,
      );
    }
    await onPush?.call(note);
    pushed.add(note.title);
  }
}

void main() {
  late Database db;
  late NoteRepository repo;

  setUp(() async {
    db = await openMemoryDb();
    var tick = DateTime(2026, 9, 18);
    repo = NoteRepository(
      openDb: () async => db,
      clock: () => tick = tick.add(const Duration(seconds: 1)),
    );
    await repo.addNote(title: 'A');
    await repo.addNote(title: 'B');
    await repo.addNote(title: 'C');
  });

  tearDown(() => db.close());

  test(
    'online: semua catatan dirty terkirim urut lama ke baru, badge 0',
    () async {
      final remote = FakeRemote();

      final result = await syncNotes(repo, remote);

      expect(remote.pushed, ['A', 'B', 'C']);
      expect(result.sent, 3);
      expect(result.stillDirty, 0);
    },
  );

  test('offline (simulasi): sync ditolak dan badge tetap', () async {
    await expectLater(
      syncNotes(repo, FakeRemote(), forceOffline: true),
      throwsA(isA<OfflineException>()),
    );
    expect(await repo.countDirty(), 3);
  });

  test(
    'koneksi putus di tengah antrean: yang terkirim saja yang bersih',
    () async {
      await expectLater(
        syncNotes(repo, FakeRemote(failAfter: 1)),
        throwsA(isA<DioException>()),
      );
      expect(await repo.countDirty(), 2);
    },
  );

  test(
    'catatan diedit saat upload tetap dirty untuk sync berikutnya',
    () async {
      final remote = FakeRemote(
        onPush: (note) async {
          if (note.title == 'B') {
            await repo.updateNote(note.id!, title: 'B (diedit)');
          }
        },
      );

      final result = await syncNotes(repo, remote);

      expect(result.sent, 2);
      expect(result.stillDirty, 1);
      final dirty = await repo.dirtyNotes();
      expect(dirty.single.title, 'B (diedit)');
    },
  );
}
