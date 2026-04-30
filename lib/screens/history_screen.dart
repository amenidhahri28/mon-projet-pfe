import 'package:flutter/material.dart';
import '../models/diagnostic.dart';
import '../models/plant_disease.dart';
import '../services/database_service.dart';
import 'result_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Diagnostic> _diagnostics = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDiagnostics();
  }

  Future<void> _loadDiagnostics() async {
    final db = DatabaseService.instance;
    final diagnostics = await db.getAllDiagnostics();
    setState(() {
      _diagnostics = diagnostics;
      _isLoading = false;
    });
  }

  PlantDisease _toPlantDisease(Diagnostic diag) {
    final bool isHealthy = diag.type == 'sain';
    return PlantDisease(
      name: diag.diseaseName,
      type: diag.type,
      severity: isHealthy ? '' : diag.severity,   // ← correction
      treatment: diag.treatment ?? '',
      recommendations: diag.recommendations ?? '',
      prevention: diag.prevention ?? '',
      confidence: diag.confidence ?? 0.0,
      top3: [],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique des diagnostics'),
        backgroundColor: Colors.green,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _diagnostics.isEmpty
              ? const Center(child: Text('Aucun diagnostic enregistré'))
              : ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: _diagnostics.length,
                  itemBuilder: (context, index) {
                    final diag = _diagnostics[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      child: ListTile(
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                diag.diseaseName,
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _formatDate(diag.date),
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                        subtitle: Text('Confiance : ${(diag.confidence! * 100).toStringAsFixed(1)}%'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ResultScreen(disease: _toPlantDisease(diag)),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
  }
}