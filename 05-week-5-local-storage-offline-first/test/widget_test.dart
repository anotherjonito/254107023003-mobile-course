import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:offline_notes/data/local/note.dart';
import 'package:offline_notes/data/providers.dart';
import 'package:offline_notes/data/repositories/note_repository.dart';
import 'package:offline_notes/main.dart';
import 'package:offline_notes/pages/notes_page.dart';
import 'package:offline_notes/widgets/note_tile.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Repository di memori agar widget test tidak menyentuh SQLite.
class InMemoryNoteRepository extends NoteRepository {
  InMemoryNoteRepository() : super(openDb: () => throw UnimplementedError());

  final _notes = <Note>[];
  var _nextId = 1;

  @override
  Future<List<Note>> fetchNotes() async => List.of(_notes.reversed);

  @override
  Future<Note> addNote({required String title, String body = ''}) async {
    final note = Note(
      id: _nextId++,
      title: title,
      body: body,
      updatedAt: DateTime(2026, 9, 18, 10),
      dirty: true,
    );
    _notes.add(note);
    return note;
  }
}

void main() {
  testWidgets('NoteTile menampilkan badge "Belum tersinkron" bila dirty', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              NoteTile(
                note: Note(
                  title: 'Dirty',
                  updatedAt: DateTime(2026),
                  dirty: true,
                ),
              ),
              NoteTile(
                note: Note(title: 'Bersih', updatedAt: DateTime(2026)),
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Belum tersinkron'), findsOneWidget);
    expect(find.byTooltip('Tersinkron'), findsOneWidget);
  });

  testWidgets('NotesPage: kosong → tambah catatan → badge 1 belum tersinkron', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(InMemoryNoteRepository()),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Belum ada catatan.'), findsOneWidget);

    await tester.tap(find.byTooltip('Tambah catatan'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    expect(find.text('Judul wajib diisi'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'Belanja');
    await tester.tap(find.text('Simpan'));
    await tester.pumpAndSettle();

    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('1 catatan belum tersinkron'), findsOneWidget);
  });

  testWidgets('waktu buka dicatat saat aplikasi start', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(InMemoryNoteRepository()),
        ],
        child: const OfflineNotesApp(),
      ),
    );
    await tester.pumpAndSettle();

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('last_opened_at'), isNotNull);
  });

  testWidgets('membuka halaman tidak memunculkan snackbar sync', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          noteRepositoryProvider.overrideWithValue(InMemoryNoteRepository()),
        ],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('tombol sync dibacakan lengkap, bukan hanya angka badge', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final repo = InMemoryNoteRepository();
    await repo.addNote(title: 'A');
    await repo.addNote(title: 'B');
    await tester.pumpWidget(
      ProviderScope(
        overrides: [noteRepositoryProvider.overrideWithValue(repo)],
        child: const MaterialApp(home: NotesPage()),
      ),
    );
    await tester.pumpAndSettle();

    final node = tester.getSemantics(
      find.byTooltip('Sinkronkan (2 belum tersinkron)'),
    );
    // Android memakai label lebih dulu daripada tooltip. Sebelum diperbaiki,
    // label berisi "2" sehingga TalkBack hanya membacakan angka.
    expect(node.getSemanticsData().tooltip, 'Sinkronkan (2 belum tersinkron)');
    expect(node.label, isEmpty);
    semantics.dispose();
  });
}
