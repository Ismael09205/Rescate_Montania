import 'package:sqflite/sqflite.dart';

/// Cola local de mensajes sin enviar.
class MessageLocalDataSource {
  static const _databaseName = 'messages_queue.db';
  static const _table = 'pending_messages';

  Database? _database;

  Future<Database> _open() async {
    final existing = _database;
    if (existing != null) return existing;
    final database = await openDatabase(
      _databaseName,
      version: 1,
      onCreate: (db, _) => db.execute('''
        CREATE TABLE $_table (
          id TEXT PRIMARY KEY,
          climber_id TEXT NOT NULL,
          sender_role TEXT NOT NULL,
          body TEXT NOT NULL,
          sent_at TEXT NOT NULL,
          status TEXT NOT NULL
        )
      '''),
    );
    _database = database;
    return database;
  }

  Future<void> insert(Map<String, Object?> row) async {
    final db = await _open();
    await db.insert(_table, row, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, Object?>>> pending() async {
    final db = await _open();
    return db.query(_table, orderBy: 'sent_at ASC');
  }

  Future<void> updateStatus(String id, String status) async {
    final db = await _open();
    await db.update(
      _table,
      {'status': status},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> delete(String id) async {
    final db = await _open();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }
}
