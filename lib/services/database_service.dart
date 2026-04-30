import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/diagnostic.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;

  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('diagnostics.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // Upgraded version to 2
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE diagnostics (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        diseaseName TEXT NOT NULL,
        type TEXT NOT NULL,
        severity TEXT NOT NULL,
        imagePath TEXT NOT NULL,
        date TEXT NOT NULL,
        treatment TEXT,
        recommendations TEXT,
        prevention TEXT,
        top3Json TEXT,
        confidence REAL
      )
    ''');
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE diagnostics ADD COLUMN top3Json TEXT;');
      await db.execute('ALTER TABLE diagnostics ADD COLUMN confidence REAL;');
    }
  }

  Future<int> insertDiagnostic(Diagnostic diagnostic) async {
    final db = await database;
    return await db.insert('diagnostics', diagnostic.toMap());
  }

  Future<List<Diagnostic>> getAllDiagnostics() async {
    final db = await database;
    final result = await db.query(
      'diagnostics',
      orderBy: 'date DESC',
    );
    return result.map((map) => Diagnostic.fromMap(map)).toList();
  }

  Future<Diagnostic?> getDiagnostic(int id) async {
    final db = await database;
    final result = await db.query(
      'diagnostics',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Diagnostic.fromMap(result.first);
    }
    return null;
  }

  Future<int> deleteDiagnostic(int id) async {
    final db = await database;
    return await db.delete(
      'diagnostics',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deleteAllDiagnostics() async {
    final db = await database;
    return await db.delete('diagnostics');
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}

