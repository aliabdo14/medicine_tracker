import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/medicine_record.dart';

class DatabaseHelper {
  // Singleton pattern: one shared instance used across the whole app.
  static final DatabaseHelper instance = DatabaseHelper._internal();
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'medicine_tracker.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE records(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            category TEXT NOT NULL,
            dose TEXT NOT NULL,
            quantity INTEGER NOT NULL,
            instructions TEXT,
            notes TEXT,
            date TEXT NOT NULL,
            time TEXT NOT NULL
          )
        ''');
      },
    );
  }

  // Insert a new record. Returns the id of the inserted row.
  Future<int> insertRecord(MedicineRecord record) async {
    final db = await database;
    return await db.insert('records', record.toMap());
  }

  // Get all records, most recent first.
  Future<List<MedicineRecord>> getAllRecords() async {
    final db = await database;
    final maps = await db.query('records', orderBy: 'id DESC');
    return maps.map((map) => MedicineRecord.fromMap(map)).toList();
  }

  // Delete a record by its id.
  Future<int> deleteRecord(int id) async {
    final db = await database;
    return await db.delete('records', where: 'id = ?', whereArgs: [id]);
  }

  // Search records by name (used for the search bonus feature).
  Future<List<MedicineRecord>> searchRecords(String query) async {
    final db = await database;
    final maps = await db.query(
      'records',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'id DESC',
    );
    return maps.map((map) => MedicineRecord.fromMap(map)).toList();
  }
}
