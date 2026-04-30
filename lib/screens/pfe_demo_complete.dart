import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class PfeDemoCompleteScreen extends StatefulWidget {
  const PfeDemoCompleteScreen({super.key});

  @override
  State<PfeDemoCompleteScreen> createState() => _PfeDemoCompleteScreenState();
}

class _PfeDemoCompleteScreenState extends State<PfeDemoCompleteScreen> {
  List<Map<String, dynamic>> _diagnostics = [];
  bool _isLoading = true;
  int _diagnosticCount = 0;
  String _sourceDB = "Recherche...";
  String _debugInfo = "";

  @override
  void initState() {
    super.initState();
    _loadAllDiagnostics();
  }

  Future<void> _loadAllDiagnostics() async {
    setState(() {
      _isLoading = true;
      _diagnostics = [];
      _debugInfo = "";
    });
    
    try {
      var databasesPath = await getDatabasesPath();
      
      // Liste des bases possibles
      List<String> possibleDBs = [
        'agrismart.db',
        'diagnostics.db',
      ];
      
      for (String dbName in possibleDBs) {
        try {
          String path = join(databasesPath, dbName);
          Database db = await openDatabase(path);
          
          // Vérifier si la table diagnostics existe
          List<Map<String, dynamic>> tables = await db.rawQuery(
            "SELECT name FROM sqlite_master WHERE type='table' AND name='diagnostics'"
          );
          
          if (tables.isNotEmpty) {
            // Récupérer les diagnostics
            List<Map<String, dynamic>> results = await db.query(
              'diagnostics', 
              orderBy: 'date DESC'
            );
            
            if (results.isNotEmpty) {
              _diagnostics.addAll(results);
              _sourceDB = dbName;
              
              // Afficher les noms des champs pour déboguer
              _debugInfo = "Champs: ${results.first.keys.join(', ')}";
              print("Champs trouvés: ${results.first.keys.join(', ')}");
            }
          }
          
          await db.close();
        } catch (e) {
          print("Erreur avec $dbName: $e");
        }
      }
      
      _diagnosticCount = _diagnostics.length;
      
    } catch (e) {
      print("Erreur générale: $e");
      _debugInfo = "Erreur: $e";
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _getMaladie(Map<String, dynamic> diag) {
    // Afficher TOUS les champs pour voir ce qu'il y a
    print("Diagnostic brut: $diag");
    
    // Essayer tous les noms possibles
    if (diag.containsKey('maladie')) return diag['maladie'].toString();
    if (diag.containsKey('disease')) return diag['disease'].toString();
    if (diag.containsKey('nom')) return diag['nom'].toString();
    if (diag.containsKey('name')) return diag['name'].toString();
    if (diag.containsKey('label')) return diag['label'].toString();
    if (diag.containsKey('prediction')) return diag['prediction'].toString();
    if (diag.containsKey('result')) return diag['result'].toString();
    if (diag.containsKey('diagnosis')) return diag['diagnosis'].toString();
    
    // Si rien trouvé, retourner le premier champ
    if (diag.isNotEmpty) {
      String firstKey = diag.keys.first;
      return diag[firstKey].toString();
    }
    
    return 'Maladie non spécifiée';
  }

  String _getConfiance(Map<String, dynamic> diag) {
    // Chercher la confiance dans tous les champs possibles
    dynamic confiance;
    
    if (diag.containsKey('confiance')) {
      confiance = diag['confiance'];
    } else if (diag.containsKey('confidence')) confiance = diag['confidence'];
    else if (diag.containsKey('score')) confiance = diag['score'];
    else if (diag.containsKey('probability')) confiance = diag['probability'];
    else if (diag.containsKey('proba')) confiance = diag['proba'];
    else if (diag.containsKey('pourcentage')) confiance = diag['pourcentage'];
    else if (diag.containsKey('accuracy')) confiance = diag['accuracy'];
    else if (diag.containsKey('precision')) confiance = diag['precision'];
    
    if (confiance == null) return 'N/A';
    
    // Convertir en pourcentage
    try {
      if (confiance is num) {
        if (confiance > 1) {
          return '${confiance.toStringAsFixed(0)}%';
        } else {
          return '${(confiance * 100).toStringAsFixed(0)}%';
        }
      } else if (confiance is String) {
        if (confiance.contains('%')) {
          return confiance;
        } else {
          double val = double.tryParse(confiance) ?? 0;
          if (val > 1) {
            return '${val.toStringAsFixed(0)}%';
          } else {
            return '${(val * 100).toStringAsFixed(0)}%';
          }
        }
      }
    } catch (e) {
      return confiance.toString();
    }
    
    return confiance.toString();
  }

  String _getDate(Map<String, dynamic> diag) {
    // Chercher la date dans tous les champs possibles
    dynamic dateValue;
    
    if (diag.containsKey('date')) {
      dateValue = diag['date'];
    } else if (diag.containsKey('created_at')) dateValue = diag['created_at'];
    else if (diag.containsKey('timestamp')) dateValue = diag['timestamp'];
    else if (diag.containsKey('datetime')) dateValue = diag['datetime'];
    else if (diag.containsKey('createdAt')) dateValue = diag['createdAt'];
    
    if (dateValue == null) return 'Date inconnue';
    
    try {
      if (dateValue is String) {
        DateTime date = DateTime.parse(dateValue);
        return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
      }
    } catch (e) {
      return dateValue.toString();
    }
    
    return dateValue.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📊 MES DIAGNOSTICS'),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadAllDiagnostics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.purple))
          : Column(
              children: [
                // Carte source
                Container(
                  margin: const EdgeInsets.all(16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.storage, color: Colors.blue),
                          const SizedBox(width: 8),
                          Text(
                            'Source: $_sourceDB',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      if (_debugInfo.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(
                          _debugInfo,
                          style: const TextStyle(fontSize: 10, color: Colors.grey),
                        ),
                      ],
                    ],
                  ),
                ),
                
                // Carte compteur
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.purple),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.bug_report, color: Colors.purple, size: 30),
                      const SizedBox(width: 10),
                      Text(
                        '$_diagnosticCount diagnostic${_diagnosticCount > 1 ? 's' : ''}',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Liste des diagnostics
                Expanded(
                  child: _diagnostics.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.info_outline, size: 50, color: Colors.grey),
                              SizedBox(height: 16),
                              Text(
                                'Aucun diagnostic trouvé',
                                style: TextStyle(fontSize: 18, color: Colors.grey),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Créez un diagnostic depuis l\'accueil',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _diagnostics.length,
                          itemBuilder: (context, index) {
                            final diag = _diagnostics[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              elevation: 2,
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Colors.purple[100],
                                  child: const Icon(Icons.agriculture, color: Colors.purple),
                                ),
                                title: Text(
                                  _getMaladie(diag),
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('Confiance: ${_getConfiance(diag)}'),
                                    Text('Date: ${_getDate(diag)}'),
                                  ],
                                ),
                                onTap: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: Text(_getMaladie(diag)),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text('Confiance: ${_getConfiance(diag)}'),
                                          const SizedBox(height: 8),
                                          Text('Date: ${_getDate(diag)}'),
                                          const SizedBox(height: 8),
                                          Text('Tous les champs:'),
                                          ...diag.keys.map((key) => Text(
                                            '$key: ${diag[key]}',
                                            style: const TextStyle(fontSize: 10),
                                          )),
                                        ],
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text('Fermer'),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
