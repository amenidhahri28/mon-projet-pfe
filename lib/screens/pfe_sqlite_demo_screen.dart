import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import "package:path/path.dart" as path;

class PfeSqliteDemoScreen extends StatefulWidget {
  const PfeSqliteDemoScreen({super.key});

  @override
  State<PfeSqliteDemoScreen> createState() => _PfeSqliteDemoScreenState();
}

class _PfeSqliteDemoScreenState extends State<PfeSqliteDemoScreen> {
  List<Map<String, dynamic>> _diagnostics = [];
  List<Map<String, dynamic>> _users = [];
  String _dbPath = "Chargement...";
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() => _isLoading = true);
    
    try {
      var databasesPath = await getDatabasesPath();
      String dbPath = path.join(databasesPath, 'agrismart.db');
      _dbPath = dbPath;

      Database db = await openDatabase(dbPath);

      // Créer les tables si elles n'existent pas
      await db.execute('''
        CREATE TABLE IF NOT EXISTS diagnostics (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          imagePath TEXT,
          maladie TEXT,
          confiance REAL,
          date TEXT,
          traitement TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS utilisateurs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          nom TEXT,
          email TEXT UNIQUE,
          dateInscription TEXT
        )
      ''');

      // Ajouter des données de test si la table est vide
      List<Map<String, dynamic>> existingDiag = await db.query('diagnostics');
      if (existingDiag.isEmpty) {
        await db.insert('diagnostics', {
          'imagePath': '/storage/test/tomate1.jpg',
          'maladie': 'Mildiou de la tomate',
          'confiance': 0.95,
          'date': DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
          'traitement': 'Appliquez du cuivre ou du soufre'
        });
        
        await db.insert('diagnostics', {
          'imagePath': '/storage/test/ble1.jpg',
          'maladie': 'Rouille du blé',
          'confiance': 0.88,
          'date': DateTime.now().subtract(const Duration(days: 5)).toIso8601String(),
          'traitement': 'Fongicide à base de triazole'
        });
      }

      List<Map<String, dynamic>> existingUsers = await db.query('utilisateurs');
      if (existingUsers.isEmpty) {
        await db.insert('utilisateurs', {
          'nom': 'Agriculteur Test',
          'email': 'test@agrismart.com',
          'dateInscription': DateTime.now().subtract(const Duration(days: 30)).toIso8601String()
        });
      }

      _diagnostics = await db.query('diagnostics', orderBy: 'date DESC');
      _users = await db.query('utilisateurs');
      
      await db.close();
      
    } catch (e) {
      print("Erreur: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 PFE - BASE SQLITE'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.purple))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Emplacement
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('📁 EMPLACEMENT', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          SelectableText(_dbPath, style: const TextStyle(fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Statistiques
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStat('Diagnostics', _diagnostics.length, Icons.bug_report, Colors.blue),
                          _buildStat('Utilisateurs', _users.length, Icons.people, Colors.green),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Commande ADB
                  Card(
                    color: Colors.grey[900],
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Text('💻 COMMANDE ADB', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.all(8),
                            color: Colors.black,
                            child: const SelectableText(
                              'adb exec-out run-as com.ameni.agrismart cat databases/agrismart.db > C:\\Users\\votre_nom\\Desktop\\base.db',
                              style: TextStyle(color: Colors.green, fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStat(String label, int count, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color),
        Text('$count', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
        Text(label),
      ],
    );
  }
}








