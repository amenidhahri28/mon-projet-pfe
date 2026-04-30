import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/faq.dart';
import '../models/tutoriel.dart';
import '../models/contenu_pedagogique.dart';

class ContentService {
  static final ContentService instance = ContentService._init();
  static Database? _database;

  ContentService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('content.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    // Table FAQ
    await db.execute('''
      CREATE TABLE faqs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        question TEXT NOT NULL,
        answer TEXT NOT NULL,
        category TEXT NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Table Tutoriels
    await db.execute('''
      CREATE TABLE tutoriels (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT NOT NULL,
        videoUrl TEXT NOT NULL,
        thumbnailUrl TEXT,
        category TEXT NOT NULL,
        duration INTEGER NOT NULL,
        createdAt TEXT NOT NULL
      )
    ''');

    // Table Contenus Pédagogiques
    await db.execute('''
      CREATE TABLE contenus_pedagogiques (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        type TEXT NOT NULL,
        videoUrl TEXT,
        imageUrl TEXT,
        category TEXT NOT NULL,
        isPublished INTEGER NOT NULL DEFAULT 1,
        createdAt TEXT NOT NULL,
        updatedAt TEXT
      )
    ''');
  }

  // ========== FAQ ==========
  Future<int> insertFAQ(FAQ faq) async {
    final db = await database;
    return await db.insert('faqs', faq.toMap());
  }

  Future<List<FAQ>> getAllFAQs() async {
    final db = await database;
    final result = await db.query('faqs', orderBy: 'createdAt DESC');
    return result.map((map) => FAQ.fromMap(map)).toList();
  }

  Future<List<FAQ>> getFAQsByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'faqs',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => FAQ.fromMap(map)).toList();
  }

  Future<int> updateFAQ(FAQ faq) async {
    final db = await database;
    return await db.update(
      'faqs',
      faq.toMap(),
      where: 'id = ?',
      whereArgs: [faq.id],
    );
  }

  Future<int> deleteFAQ(int id) async {
    final db = await database;
    return await db.delete('faqs', where: 'id = ?', whereArgs: [id]);
  }

  // ========== Tutoriels ==========
  Future<int> insertTutoriel(Tutoriel tutoriel) async {
    final db = await database;
    return await db.insert('tutoriels', tutoriel.toMap());
  }

  Future<List<Tutoriel>> getAllTutoriels() async {
    final db = await database;
    final result = await db.query('tutoriels', orderBy: 'createdAt DESC');
    return result.map((map) => Tutoriel.fromMap(map)).toList();
  }

  Future<List<Tutoriel>> getTutorielsByCategory(String category) async {
    final db = await database;
    final result = await db.query(
      'tutoriels',
      where: 'category = ?',
      whereArgs: [category],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Tutoriel.fromMap(map)).toList();
  }

  Future<int> updateTutoriel(Tutoriel tutoriel) async {
    final db = await database;
    return await db.update(
      'tutoriels',
      tutoriel.toMap(),
      where: 'id = ?',
      whereArgs: [tutoriel.id],
    );
  }

  Future<int> deleteTutoriel(int id) async {
    final db = await database;
    return await db.delete('tutoriels', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> deleteAllTutoriels() async {
    final db = await database;
    await db.delete('tutoriels');
  }

  // ========== Contenus Pédagogiques ==========
  Future<int> insertContenu(ContenuPedagogique contenu) async {
    final db = await database;
    return await db.insert('contenus_pedagogiques', contenu.toMap());
  }

  Future<List<ContenuPedagogique>> getAllContenus() async {
    final db = await database;
    final result = await db.query('contenus_pedagogiques', orderBy: 'createdAt DESC');
    return result.map((map) => ContenuPedagogique.fromMap(map)).toList();
  }

  Future<List<ContenuPedagogique>> getContenusPublished() async {
    final db = await database;
    final result = await db.query(
      'contenus_pedagogiques',
      where: 'isPublished = ?',
      whereArgs: [1],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => ContenuPedagogique.fromMap(map)).toList();
  }

  Future<ContenuPedagogique?> getContenu(int id) async {
    final db = await database;
    final result = await db.query(
      'contenus_pedagogiques',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return ContenuPedagogique.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateContenu(ContenuPedagogique contenu) async {
    final db = await database;
    final updatedMap = contenu.toMap();
    updatedMap['updatedAt'] = DateTime.now().toIso8601String();
    return await db.update(
      'contenus_pedagogiques',
      updatedMap,
      where: 'id = ?',
      whereArgs: [contenu.id],
    );
  }

  Future<int> deleteContenu(int id) async {
    final db = await database;
    return await db.delete(
      'contenus_pedagogiques',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}





