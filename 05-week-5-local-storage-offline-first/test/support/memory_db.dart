import 'package:offline_notes/data/local/db.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Database SQLite in-memory dengan skema aplikasi yang sama persis.
Future<Database> openMemoryDb() async {
  sqfliteFfiInit();
  return databaseFactoryFfi.openDatabase(
    inMemoryDatabasePath,
    options: OpenDatabaseOptions(
      version: 1,
      onCreate: createSchema,
      singleInstance: false,
    ),
  );
}
