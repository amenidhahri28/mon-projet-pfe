import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io';

class SqliteExplorerScreen extends StatefulWidget {
  const SqliteExplorerScreen({super.key});

  @override
  State<SqliteExplorerScreen> createState() => _SqliteExplorerScreenState();
}

class _SqliteExplorerScreenState extends State<SqliteExplorerScreen> {
  List<Map<String, dynamic>> _databases = [];
  bool _isLoading = true;
  String _currentPath = '';

  @override
  void initState() {
    super.initState();
    _loadDatabases();
  }

  Future<void> _loadDatabases() async {
    try {
      final databasesPath = await getDatabasesPath();
      _currentPath = databasesPath;
      
      final dir = Directory(databasesPath);
      List<Map<String, dynamic>> dbs = [];
      
      if (await dir.exists()) {
        final files = await dir.list().toList();
        
        for (var file in files) {
          if (file.path.endsWith('.db')) {
            final dbInfo = {
              'name': file.path.split('/').last,
              'path': file.path,
              'size': await File(file.path).length(),
              'tables': [],
            };
            
            try {
              final db = await openDatabase(file.path);
              
              // Get tables
              final tables = await db.rawQuery(
                "SELECT name FROM sqlite_master WHERE type='table' ORDER BY name"
              );
              
              for (var table in tables) {
                final tableName = table['name'] as String;
                
                // Count rows
                final countResult = await db.rawQuery(
                  'SELECT COUNT(*) as count FROM "$tableName"'
                );
                final count = countResult.first['count'] as int;
                
                // Get sample data
                List<Map<String, dynamic>> sampleData = [];
                if (count > 0) {
                  sampleData = await db.query(tableName, limit: 2);
                }
                
                // Get columns
                final columns = await db.rawQuery('PRAGMA table_info("$tableName")');
                
                dbInfo['tables'].add({
                  'name': tableName,
                  'count': count,
                  'columns': columns,
                  'sample': sampleData,
                });
              }
              
              await db.close();
            } catch (e) {
              dbInfo['error'] = e.toString();
            }
            
            dbs.add(dbInfo);
          }
        }
      }
      
      if (mounted) {
        setState(() {
          _databases = dbs;
          _isLoading = false;
        });
      }
    } catch (e) {
      print('Error loading databases: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Widget _buildTableCard(Map<String, dynamic> table) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: ExpansionTile(
        title: Text('?? ${table['name']} (${table['count']} rows)'),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Columns
                const Text('Columns:', style: TextStyle(fontWeight: FontWeight.bold)),
                ...(table['columns'] as List).map((column) {
                  return Text('  • ${column['name']} (${column['type']})');
                }).toList(),
                
                const SizedBox(height: 16),
                
                // Sample data
                if ((table['sample'] as List).isNotEmpty)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Sample data:', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...(table['sample'] as List).map((row) {
                        return Text('  ?? $row');
                      }).toList(),
                    ],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SQLite Explorer'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDatabases,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _databases.isEmpty
              ? const Center(child: Text('No SQLite databases found'))
              : ListView(
                  children: [
                    // Database path
                    Card(
                      margin: const EdgeInsets.all(16),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Database Path:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            SelectableText(_currentPath),
                            const SizedBox(height: 8),
                            Text(
                              'Found ${_databases.length} .db file(s)',
                              style: const TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    // Database list
                    ..._databases.map((db) {
                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ExpansionTile(
                          leading: const Icon(Icons.storage),
                          title: Text(db['name']),
                          subtitle: Text('${(db['size'] / 1024).toStringAsFixed(2)} KB'),
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Path: ${db['path']}'),
                                  const SizedBox(height: 16),
                                  
                                  if (db.containsKey('error'))
                                    Text(
                                      'Error: ${db['error']}',
                                      style: const TextStyle(color: Colors.red),
                                    )
                                  else if ((db['tables'] as List).isEmpty)
                                    const Text('No tables found')
                                  else
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Tables:',
                                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                        ),
                                        const SizedBox(height: 8),
                                        ...(db['tables'] as List).map((table) => _buildTableCard(table)).toList(),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ],
                ),
    );
  }
}
