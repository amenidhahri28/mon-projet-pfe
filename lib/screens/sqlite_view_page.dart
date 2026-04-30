import 'package:flutter/material.dart';
import '../services/database_service.dart';
import '../models/diagnostic.dart';
import 'package:intl/intl.dart';
import 'dart:io';

class SqliteViewPage extends StatefulWidget {
  const SqliteViewPage({super.key});

  @override
  State<SqliteViewPage> createState() => _SqliteViewPageState();
}

class _SqliteViewPageState extends State<SqliteViewPage> {
  final DatabaseService _databaseService = DatabaseService.instance;
  List<Diagnostic> _diagnostics = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDiagnostics();
  }

  Future<void> _loadDiagnostics() async {
    setState(() => _isLoading = true);
    final diagnostics = await _databaseService.getAllDiagnostics();
    setState(() {
      _diagnostics = diagnostics;
      _isLoading = false;
    });
  }

  Future<void> _deleteDiagnostic(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce diagnostic ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _databaseService.deleteDiagnostic(id);
      _loadDiagnostics();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Diagnostic supprimé')));
    }
  }

  Color _getSeverityColor(String severity, {bool isHealthy = false}) {
    if (isHealthy) return Colors.grey;
    switch (severity.toLowerCase()) {
      case 'faible': return Colors.green;
      case 'moyenne': return Colors.orange;
      case 'élevée': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type.toLowerCase()) {
      case 'maladie': return Icons.bug_report;
      case 'carence': return Icons.warning;
      case 'stress': return Icons.thermostat;
      default: return Icons.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostics SQLite'),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _loadDiagnostics, tooltip: 'Actualiser')],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _diagnostics.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('Aucun diagnostic trouvé', style: TextStyle(color: Colors.grey[600])),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDiagnostics,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _diagnostics.length,
                    itemBuilder: (context, index) {
                      final diagnostic = _diagnostics[index];
                      final bool isHealthy = diagnostic.type == 'sain';

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getSeverityColor(diagnostic.severity, isHealthy: isHealthy).withOpacity(0.2),
                            child: Icon(_getTypeIcon(diagnostic.type), color: _getSeverityColor(diagnostic.severity, isHealthy: isHealthy)),
                          ),
                          title: Text(diagnostic.diseaseName, style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  if (!isHealthy) ...[
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: _getSeverityColor(diagnostic.severity).withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        diagnostic.severity,
                                        style: TextStyle(color: _getSeverityColor(diagnostic.severity), fontSize: 10, fontWeight: FontWeight.w500),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                  ],
                                  Expanded(
                                    child: Text(
                                      diagnostic.type,
                                      style: TextStyle(color: Colors.grey[600], fontSize: 12),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('dd/MM/yyyy à HH:mm').format(diagnostic.date),
                                style: TextStyle(color: Colors.grey[600], fontSize: 12),
                              ),
                            ],
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteDiagnostic(diagnostic.id!),
                          ),
                          onTap: () {
                            showDialog(
                              context: context,
                              builder: (context) => Dialog(
                                child: SingleChildScrollView(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              diagnostic.diseaseName,
                                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                          IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                                        ],
                                      ),
                                      const SizedBox(height: 16),
                                      if (File(diagnostic.imagePath).existsSync())
                                        Image.file(File(diagnostic.imagePath), height: 200, fit: BoxFit.cover),
                                      const SizedBox(height: 16),
                                      _buildDetailRow('Type', diagnostic.type),
                                      if (!isHealthy) _buildDetailRow('Gravité', diagnostic.severity),
                                      _buildDetailRow('Date', DateFormat('dd/MM/yyyy à HH:mm').format(diagnostic.date)),
                                      if (diagnostic.treatment != null && diagnostic.treatment!.isNotEmpty)
                                        _buildDetailRow('Traitement', diagnostic.treatment!),
                                      if (diagnostic.recommendations != null && diagnostic.recommendations!.isNotEmpty)
                                        _buildDetailRow('Recommandations', diagnostic.recommendations!),
                                      if (diagnostic.prevention != null && diagnostic.prevention!.isNotEmpty)
                                        _buildDetailRow('Prévention', diagnostic.prevention!),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text('$label:', style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}