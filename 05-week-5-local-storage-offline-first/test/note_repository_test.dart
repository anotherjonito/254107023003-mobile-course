import 'package:flutter_test/flutter_test.dart';
import 'package:offline_notes/data/repositories/note_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'support/memory_db.dart';

void main() {
  late Database db;
  late DateTime now;
  late NoteRepository repo;

  setUp(() async {
    db = await openMemoryDb();
    now = DateTime(2026, 9, 18, 8);
    repo = NoteRepository(
      openDb: () async => db,
      clock: () => now = now.add(const Duration(minutes: 1)),
    );
  });

  tearDown(() => db.close());

  test('catatan baru tersimpan dirty dan daftar urut terbaru dulu', () async {
    await repo.addNote(title: 'Pertama');
    await repo.addNote(title: 'Kedua', body: 'isi');

    final notes = await repo.fetchNotes();
    expect(notes.map((n) => n.title), ['Kedua', 'Pertama']);
    expect(notes.every((n) => n.dirty), isTrue);
    expect(await repo.countDirty(), 2);
  });

  test('update menandai dirty lagi dan memperbarui updated_at', () async {
    final note = await repo.addNote(title: 'Draft');
    await repo.markSynced(note);
    expect(await repo.countDirty(), 0);

    final updated = await repo.updateNote(note.id!, title: 'Final');

    expect(updated!.title, 'Final');
    expect(updated.dirty, isTrue);
    expect(updated.updatedAt.isAfter(note.updatedAt), isTrue);
  });

  test(
    'markSynced menolak versi lama (edit saat upload tetap dirty)',
    () async {
      final sent = await repo.addNote(title: 'v1');
      await repo.updateNote(sent.id!, title: 'v2'); // diedit sebelum ACK tiba

      final cleared = await repo.markSynced(sent);

      expect(cleared, isFalse);
      expect((await repo.getNote(sent.id!))!.dirty, isTrue);
    },
  );

  test('hapus dan getNote untuk id yang tidak ada', () async {
    final note = await repo.addNote(title: 'Sementara');
    await repo.deleteNote(note.id!);

    expect(await repo.getNote(note.id!), isNull);
    expect(await repo.updateNote(note.id!, title: 'x'), isNull);
  });

  test(
    '1.000 catatan: antrean dirty memakai indeks (dirty, updated_at)',
    () async {
      final batch = db.batch();
      for (var i = 0; i < 1000; i++) {
        batch.insert('notes', {
          'title': 'Catatan $i',
          'body': '',
          'updated_at': DateTime(
            2026,
            1,
            1,
          ).add(Duration(minutes: i)).toIso8601String(),
          'dirty': i % 10 == 0 ? 1 : 0,
        });
      }
      await batch.commit(noResult: true);

      expect(await repo.countDirty(), 100);
      expect((await repo.fetchNotes()).length, 1000);

      final plan = await db.rawQuery(
        'EXPLAIN QUERY PLAN SELECT * FROM notes WHERE dirty = 1 '
        'ORDER BY updated_at ASC',
      );
      expect(
        plan.map((row) => row['detail']).join(' '),
        contains('idx_notes_sync_queue'),
      );
    },
  );
}
