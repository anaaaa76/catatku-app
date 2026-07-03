import 'package:sqflite/sqflite.dart';

import '../domain/note.dart';
import 'note_database.dart';

class NoteRepository {
  Future<Database> get _db async => NoteDatabase.database;

  Future<List<Note>> getAll() async {
    final db = await _db;
    final rows = await db.query(
      NoteDatabase.tableNotes,
      orderBy: '${NoteDatabase.columnCreatedAt} DESC',
    );

    return rows.map((row) => Note.fromMap(row)).toList();
  }

  Future<Note?> getById(int id) async {
    final db = await _db;
    final rows = await db.query(
      NoteDatabase.tableNotes,
      where: '${NoteDatabase.columnId} = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return Note.fromMap(rows.first);
  }

  Future<List<Note>> search(String query) async {
    final db = await _db;
    final q = query.trim();
    if (q.isEmpty) return getAll();

    final rows = await db.query(
      NoteDatabase.tableNotes,
      where: 'LOWER(${NoteDatabase.columnTitle}) LIKE ? OR LOWER(${NoteDatabase.columnContent}) LIKE ?',
      whereArgs: ['%${q.toLowerCase()}%', '%${q.toLowerCase()}%'],
      orderBy: '${NoteDatabase.columnCreatedAt} DESC',
    );

    return rows.map((row) => Note.fromMap(row)).toList();
  }

  Future<int> create(Note note) async {
    final db = await _db;
    return db.insert(
      NoteDatabase.tableNotes,
      {
        NoteDatabase.columnTitle: note.title,
        NoteDatabase.columnContent: note.content,
        NoteDatabase.columnCreatedAt: note.createdAt,
      },
    );
  }

  Future<int> update(Note note) async {
    if (note.id == null) {
      throw ArgumentError('Note.id is required for update');
    }

    final db = await _db;
    return db.update(
      NoteDatabase.tableNotes,
      {
        NoteDatabase.columnTitle: note.title,
        NoteDatabase.columnContent: note.content,
        NoteDatabase.columnCreatedAt: note.createdAt,
      },
      where: '${NoteDatabase.columnId} = ?',
      whereArgs: [note.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await _db;
    return db.delete(
      NoteDatabase.tableNotes,
      where: '${NoteDatabase.columnId} = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAll() async {
    final db = await _db;
    return db.delete(NoteDatabase.tableNotes);
  }
}


