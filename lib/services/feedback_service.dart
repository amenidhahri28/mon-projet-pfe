import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/feedback.dart';

class FeedbackService {
  static final FeedbackService instance = FeedbackService._init();
  static Database? _database;

  FeedbackService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('feedback.db');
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
    await db.execute('''
      CREATE TABLE feedbacks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        type TEXT NOT NULL,
        subject TEXT NOT NULL,
        message TEXT NOT NULL,
        createdAt TEXT NOT NULL,
        isRead INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<int> insertFeedback(Feedback feedback) async {
    final db = await database;
    return await db.insert('feedbacks', feedback.toMap());
  }

  Future<List<Feedback>> getAllFeedbacks() async {
    final db = await database;
    final result = await db.query('feedbacks', orderBy: 'createdAt DESC');
    return result.map((map) => Feedback.fromMap(map)).toList();
  }

  Future<List<Feedback>> getFeedbacksByType(String type) async {
    final db = await database;
    final result = await db.query(
      'feedbacks',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => Feedback.fromMap(map)).toList();
  }

  Future<Feedback?> getFeedback(int id) async {
    final db = await database;
    final result = await db.query(
      'feedbacks',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return Feedback.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateFeedback(Feedback feedback) async {
    final db = await database;
    return await db.update(
      'feedbacks',
      feedback.toMap(),
      where: 'id = ?',
      whereArgs: [feedback.id],
    );
  }

  Future<int> deleteFeedback(int id) async {
    final db = await database;
    return await db.delete('feedbacks', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}





