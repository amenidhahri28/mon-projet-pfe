import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/centre_agricole.dart';

class CenterService {
  static final CenterService instance = CenterService._init();
  static Database? _database;

  CenterService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('centers.db');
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
      CREATE TABLE centres_agricoles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        type TEXT NOT NULL,
        latitude REAL NOT NULL,
        longitude REAL NOT NULL,
        address TEXT,
        phone TEXT,
        email TEXT,
        description TEXT,
        visitCount INTEGER NOT NULL DEFAULT 0,
        interactionCount INTEGER NOT NULL DEFAULT 0,
        createdAt TEXT NOT NULL,
        updatedAt TEXT
      )
    ''');

    final now = DateTime.now().toIso8601String();
    
    await db.insert('centres_agricoles', {
      'name': 'Centre Agricole Tunis',
      'type': 'Centre Agricole',
      'latitude': 36.8065,
      'longitude': 10.1815,
      'address': 'Tunis, Tunisie',
      'phone': '+216 71 123 456',
      'email': 'centre.tunis@agri.tn',
      'description': 'Centre principal de conseil agricole',
      'visitCount': 0,
      'interactionCount': 0,
      'createdAt': now,
    });

    await db.insert('centres_agricoles', {
      'name': 'Point de Vente Semences',
      'type': 'Point de Vente',
      'latitude': 36.8233,
      'longitude': 10.1706,
      'address': 'Tunis, Tunisie',
      'phone': '+216 71 789 012',
      'email': 'vente.semences@agri.tn',
      'description': 'Point de vente de semences et engrais',
      'visitCount': 0,
      'interactionCount': 0,
      'createdAt': now,
    });
  }

  Future<int> insertCentre(CentreAgricole centre) async {
    final db = await database;
    return await db.insert('centres_agricoles', centre.toMap());
  }

  Future<List<CentreAgricole>> getAllCentres() async {
    final db = await database;
    final result = await db.query(
      'centres_agricoles',
      orderBy: 'createdAt DESC',
    );
    return result.map((map) => CentreAgricole.fromMap(map)).toList();
  }

  Future<CentreAgricole?> getCentre(int id) async {
    final db = await database;
    final result = await db.query(
      'centres_agricoles',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (result.isNotEmpty) {
      return CentreAgricole.fromMap(result.first);
    }
    return null;
  }

  Future<int> updateCentre(CentreAgricole centre) async {
    final db = await database;
    final updatedMap = centre.toMap();
    updatedMap['updatedAt'] = DateTime.now().toIso8601String();
    return await db.update(
      'centres_agricoles',
      updatedMap,
      where: 'id = ?',
      whereArgs: [centre.id],
    );
  }

  Future<int> incrementVisitCount(int id) async {
    final centre = await getCentre(id);
    if (centre != null) {
      final updated = CentreAgricole(
        id: centre.id,
        name: centre.name,
        type: centre.type,
        latitude: centre.latitude,
        longitude: centre.longitude,
        address: centre.address,
        phone: centre.phone,
        email: centre.email,
        description: centre.description,
        visitCount: centre.visitCount + 1,
        interactionCount: centre.interactionCount,
        createdAt: centre.createdAt,
        updatedAt: DateTime.now(),
      );
      return await updateCentre(updated);
    }
    return 0;
  }

  Future<int> incrementInteractionCount(int id) async {
    final centre = await getCentre(id);
    if (centre != null) {
      final updated = CentreAgricole(
        id: centre.id,
        name: centre.name,
        type: centre.type,
        latitude: centre.latitude,
        longitude: centre.longitude,
        address: centre.address,
        phone: centre.phone,
        email: centre.email,
        description: centre.description,
        visitCount: centre.visitCount,
        interactionCount: centre.interactionCount + 1,
        createdAt: centre.createdAt,
        updatedAt: DateTime.now(),
      );
      return await updateCentre(updated);
    }
    return 0;
  }

  Future<int> deleteCentre(int id) async {
    final db = await database;
    return await db.delete(
      'centres_agricoles',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> close() async {
    final db = await database;
    await db.close();
  }
}