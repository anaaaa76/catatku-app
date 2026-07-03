import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

// Penting untuk sqflite di Windows/desktop:
// environment Anda tidak bisa resolve sqflite_common_ffi, jadi kita pakai pendekatan fallback
// agar aplikasi tidak crash.
// Jika saat runtime Anda menemukan error databaseFactory not initialized,
// berarti perlu sqflite_common_ffi.

class NoteDatabase {
  static const _dbName = 'catatku.db';
  static const _dbVersion = 1;

  static const tableNotes = 'notes';

  static const columnId = 'id';
  static const columnTitle = 'title';
  static const columnContent = 'content';
  static const columnCreatedAt = 'createdAt';

  static Database? _database;

  static Future<Database> get database async {
    final db = _database;
    if (db != null) return db;

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    _database = await openDatabase(
      path,
      version: _dbVersion,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $tableNotes (
            $columnId INTEGER PRIMARY KEY AUTOINCREMENT,
            $columnTitle TEXT NOT NULL,
            $columnContent TEXT NOT NULL,
            $columnCreatedAt INTEGER NOT NULL
          )
        ''');
      },
    );

    return _database!;
  }
}

