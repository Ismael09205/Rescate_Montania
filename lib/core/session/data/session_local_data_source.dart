import 'package:sqflite/sqflite.dart';

/// Guarda el rol elegido en una base SQLite del teléfono.
class SessionLocalDataSource {
  static const _databaseName = 'session.db';
  static const _table = 'session';
  static const _roleKey = 'role';

  Database? _database;

  Future<Database> _open() async {
    final existing = _database;
    if (existing != null) return existing;
    // Un nombre relativo se guarda en la carpeta de bases de datos de la app.
    final database = await openDatabase(
      _databaseName,
      version: 1,
      onCreate: (db, _) => db.execute(
        'CREATE TABLE $_table (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
      ),
    );
    _database = database;
    return database;
  }

  Future<String?> readRole() async {
    final db = await _open();
    final rows = await db.query(
      _table,
      columns: ['value'],
      where: 'key = ?',
      whereArgs: [_roleKey],
    );
    return rows.isEmpty ? null : rows.first['value'] as String?;
  }

  Future<void> writeRole(String role) async {
    final db = await _open();
    await db.insert(_table, {
      'key': _roleKey,
      'value': role,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> deleteRole() async {
    final db = await _open();
    await db.delete(_table, where: 'key = ?', whereArgs: [_roleKey]);
  }
}
