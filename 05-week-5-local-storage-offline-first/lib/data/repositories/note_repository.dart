import 'package:sqflite/sqflite.dart';

import '../local/db.dart';
import '../local/note.dart';

class NoteRepository {
  NoteRepository({
    Future<Database> Function()? openDb,
    DateTime Function()? clock,
  }) : _openDb = openDb ?? openNotesDb,
       _clock = clock ?? DateTime.now;

  final Future<Database> Function() _openDb;
  final DateTime Function() _clock;

  Future<List<Note>> fetchNotes() async {
    final db = await _openDb();
    final rows = await db.query('notes', orderBy: 'updated_at DESC');
    return rows.map(Note.fromMap).toList();
  }

  Future<Note?> getNote(int id) async {
    final db = await _openDb();
    final rows = await db.query(
      'notes',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    return rows.isEmpty ? null : Note.fromMap(rows.first);
  }

  Future<Note> addNote({required String title, String body = ''}) async {
    final db = await _openDb();
    final note = Note(
      title: title,
      body: body,
      updatedAt: _clock(),
      dirty: true,
    );
    final id = await db.insert('notes', note.toMap()..remove('id'));
    return Note(
      id: id,
      title: note.title,
      body: note.body,
      updatedAt: note.updatedAt,
      dirty: true,
    );
  }

  /// Setiap edit lokal menandai catatan dirty dan memperbarui `updated_at`.
  Future<Note?> updateNote(
    int id, {
    required String title,
    String body = '',
  }) async {
    final db = await _openDb();
    final now = _clock();
    final changed = await db.update(
      'notes',
      {
        'title': title,
        'body': body,
        'updated_at': now.toIso8601String(),
        'dirty': 1,
      },
      where: 'id = ?',
      whereArgs: [id],
    );
    return changed == 0 ? null : getNote(id);
  }

  Future<void> deleteNote(int id) async {
    final db = await _openDb();
    await db.delete('notes', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> countDirty() async {
    final db = await _openDb();
    final rows = await db.rawQuery(
      'SELECT COUNT(*) AS c FROM notes WHERE dirty = 1',
    );
    return (rows.first['c'] as num?)?.toInt() ?? 0;
  }

  Future<List<Note>> dirtyNotes() async {
    final db = await _openDb();
    final rows = await db.query(
      'notes',
      where: 'dirty = 1',
      orderBy: 'updated_at ASC',
    );
    return rows.map(Note.fromMap).toList();
  }

  /// Menandai bersih hanya jika versi di database masih sama dengan versi
  /// yang dikirim. Edit yang terjadi selama upload tetap dirty.
  Future<bool> markSynced(Note sent) async {
    final db = await _openDb();
    final changed = await db.update(
      'notes',
      {'dirty': 0},
      where: 'id = ? AND updated_at = ?',
      whereArgs: [sent.id, sent.updatedAt.toIso8601String()],
    );
    return changed == 1;
  }
}
