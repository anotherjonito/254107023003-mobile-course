import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

const notesDbName = 'offline_notes.db';

Future<void> createSchema(Database db, int version) async {
  await db.execute('''
    CREATE TABLE notes(
      id INTEGER PRIMARY KEY AUTOINCREMENT,
      title TEXT NOT NULL,
      body TEXT NOT NULL DEFAULT '',
      updated_at TEXT NOT NULL,
      dirty INTEGER NOT NULL DEFAULT 0
    )
  ''');
  // Antrean sync membaca `WHERE dirty = 1 ORDER BY updated_at`.
  await db.execute(
    'CREATE INDEX idx_notes_sync_queue ON notes(dirty, updated_at)',
  );
  await db.execute('''
    CREATE TABLE cached_posts(
      id INTEGER PRIMARY KEY,
      payload TEXT NOT NULL,
      cached_at TEXT NOT NULL
    )
  ''');
}

/// [factory] dan [path] bisa diganti saat test (sqflite_common_ffi +
/// database in-memory) tanpa menyentuh file database aplikasi.
Future<Database> openNotesDb({DatabaseFactory? factory, String? path}) async {
  final dbFactory = factory ?? databaseFactory;
  final dbPath =
      path ?? p.join(await dbFactory.getDatabasesPath(), notesDbName);
  return dbFactory.openDatabase(
    dbPath,
    options: OpenDatabaseOptions(version: 1, onCreate: createSchema),
  );
}
