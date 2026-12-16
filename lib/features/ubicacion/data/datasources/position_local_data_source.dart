import 'package:sqflite/sqflite.dart';

/// Cola local de posiciones sin enviar.
class PositionLocalDataSource {
  static const _databaseName = 'positions_queue.db';
  static const _table = 'pending_positions';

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
          latitude REAL NOT NULL,
          longitude REAL NOT NULL,
          altitude_m REAL,
          accuracy_m REAL,
          recorded_at TEXT NOT NULL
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
    return db.query(_table, orderBy: 'recorded_at ASC');
  }

  Future<void> delete(String id) async {
    final db = await _open();
    await db.delete(_table, where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAll() async {
    final db = await _open();
    await db.delete(_table);
  }
}
