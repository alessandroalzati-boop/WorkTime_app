import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

import '../models/work_day.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();

  static Database? _database;

  DatabaseService._init();

  // Recupera il database oppure lo inizializza.
  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('worktime.db');
    return _database!;
  }

  // Apre il database.
  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return openDatabase(
      path,
      version: 2,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  // Crea le tabelle al primo avvio.
  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE work_days (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        date TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        breakMinutes INTEGER NOT NULL,
        workedMinutes INTEGER NOT NULL
      )
    ''');

    await _createSettingsTable(db);
  }

  // Aggiorna il database senza cancellare le giornate esistenti.
  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createSettingsTable(db);
    }
  }

  // Crea la tabella delle impostazioni.
  Future<void> _createSettingsTable(Database db) async {
    await db.execute('''
      CREATE TABLE work_settings (
        id INTEGER PRIMARY KEY,
        entryTime TEXT NOT NULL,
        exitTime TEXT NOT NULL,
        breakMinutes INTEGER NOT NULL
      )
    ''');

    await db.insert('work_settings', {
      'id': 1,
      'entryTime': '09:00',
      'exitTime': '17:00',
      'breakMinutes': 60,
    });
  }

  // Recupera le impostazioni.
  Future<Map<String, dynamic>> getWorkSettings() async {
    final db = await database;

    final result = await db.query(
      'work_settings',
      where: 'id = ?',
      whereArgs: [1],
    );

    if (result.isEmpty) {
      return {'entryTime': '09:00', 'exitTime': '17:00', 'breakMinutes': 60};
    }

    return result.first;
  }

  // Salva le impostazioni.
  Future<void> saveWorkSettings({
    required String entryTime,
    required String exitTime,
    required int breakMinutes,
  }) async {
    final db = await database;

    await db.insert('work_settings', {
      'id': 1,
      'entryTime': entryTime,
      'exitTime': exitTime,
      'breakMinutes': breakMinutes,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  // Salva una giornata lavorativa.
  Future<int> insertWorkDay(WorkDay workDay) async {
    final db = await database;

    return db.insert('work_days', {
      'date': workDay.date.toIso8601String(),
      'startTime': workDay.startTime,
      'endTime': workDay.endTime,
      'breakMinutes': workDay.breakMinutes,
      'workedMinutes': workDay.workedMinutes,
    });
  }

  // Recupera tutte le giornate lavorative.
  Future<List<WorkDay>> getAllWorkDays() async {
    final db = await database;

    final result = await db.query('work_days', orderBy: 'date DESC');

    return result.map((row) {
      return WorkDay(
        date: DateTime.parse(row['date'] as String),
        startTime: row['startTime'] as String,
        endTime: row['endTime'] as String,
        breakMinutes: row['breakMinutes'] as int,
        workedMinutes: row['workedMinutes'] as int,
      );
    }).toList();
  }

  // Elimina una giornata.
  Future<int> deleteWorkDay(int id) async {
    final db = await database;

    return db.delete('work_days', where: 'id = ?', whereArgs: [id]);
  }

  // Chiude il database.
  Future<void> close() async {
    if (_database == null) return;

    await _database!.close();
    _database = null;
  }
}
