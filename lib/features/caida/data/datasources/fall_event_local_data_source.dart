import 'package:sqflite/sqflite.dart';

/// Eventos de caída sin enviar y alertas ya vistas por el rescatista.
class FallEventLocalDataSource {
  static const _databaseName = 'fall_events.db';
  static const _pending = 'pending_fall_events';
  static const _acknowledged = 'acknowledged_alerts';

  Database? _database;

  Future<Database> _open() async {
    final existing = _database;
    if (existing != null) return existing;
    final database = await openDatabase(
      _databaseName,
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE $_pending (
            id TEXT PRIMARY KEY,
            climber_id TEXT NOT NULL,
            outcome TEXT NOT NULL,
            is_simulated INTEGER NOT NULL,
            detected_at TEXT NOT NULL,
            resolved_at TEXT NOT NULL,
            latitude REAL,
            longitude REAL,
            position_recorded_at TEXT
          )
        ''');
        await db.execute('CREATE TABLE $_acknowledged (id TEXT PRIMARY KEY)');
      },
    );
    _database = database;
    return database;
  }

  Future<void> insertPending(Map<String, Object?> row) async {
    final db = await _open();
    await db.insert(_pending, {
      ...row,
      'is_simulated': row['is_simulated'] == true ? 1 : 0,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<List<Map<String, Object?>>> pending() async {
    final db = await _open();
    return db.query(_pending, orderBy: 'detected_at ASC');
  }

  Future<void> deletePending(String id) async {
    final db = await _open();
    await db.delete(_pending, where: 'id = ?', whereArgs: [id]);
  }

  Future<Set<String>> acknowledgedIds() async {
    final db = await _open();
    final rows = await db.query(_acknowledged);
    return rows.map((r) => r['id']! as String).toSet();
  }

  Future<void> acknowledge(String id) async {
    final db = await _open();
    await db.insert(_acknowledged, {
      'id': id,
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }
}
