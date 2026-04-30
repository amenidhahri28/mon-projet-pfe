import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/notification_alert.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._init();
  static Database? _database;

  NotificationService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('notifications.db');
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
      CREATE TABLE notification_alerts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        message TEXT NOT NULL,
        type TEXT NOT NULL,
        targetGroup TEXT,
        createdAt TEXT NOT NULL,
        scheduledFor TEXT,
        isSent INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }

  Future<int> insertNotification(NotificationAlert notification) async {
    final db = await database;
    return await db.insert('notification_alerts', notification.toMap());
  }

  Future<List<NotificationAlert>> getAllNotifications() async {
    final db = await database;
    final result = await db.query(
      'notification_alerts',
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => NotificationAlert.fromMap(map)).toList();
  }

  Future<List<NotificationAlert>> getNotificationsByType(String type) async {
    final db = await database;
    final result = await db.query(
      'notification_alerts',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => NotificationAlert.fromMap(map)).toList();
  }

  Future<NotificationAlert?> getNotification(int id) async {
    final db = await database;
    final result = await db.query(
      'notification_alerts',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return NotificationAlert.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateNotification(NotificationAlert notification) async {
    final db = await database;
    return await db.update(
      'notification_alerts',
      notification.toMap(),
      where: 'id = ?',
      whereArgs: [notification.id],
    );
  }

  Future<int> deleteNotification(int id) async {
    final db = await database;
    return await db.delete(
      'notification_alerts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}





