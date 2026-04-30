import 'package:flutter/material.dart';
import '../services/notification_api_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';

class AdminMessagesScreen extends StatefulWidget {
  const AdminMessagesScreen({super.key});

  @override
  State<AdminMessagesScreen> createState() => _AdminMessagesScreenState();
}

class _AdminMessagesScreenState extends State<AdminMessagesScreen> {
  List<Map<String, dynamic>> _messages = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _checkAuthAndLoad();
  }

  Future<void> _checkAuthAndLoad() async {
    setState(() { _isLoading = true; _error = null; });
    final user = await AuthService.getCurrentUser();
    if (user == null) {
      setState(() { _isLoading = false; _error = 'Veuillez vous connecter pour accéder aux messages'; });
      return;
    }
    if (user['role'] != 'admin') {
      setState(() { _isLoading = false; _error = 'Accès réservé aux administrateurs.'; });
      return;
    }
    await _loadMessages();
  }

  Future<void> _loadMessages() async {
    setState(() { _isLoading = true; _error = null; });
    final result = await NotificationApiService.getMessagesFromUsers();
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      if (result['success'] == true) {
        // ✅ Correction : utiliser la clé 'messages'
        _messages = List<Map<String, dynamic>>.from(result['messages'] ?? []);
      } else {
        _error = result['error'] as String? ?? 'Erreur de chargement';
      }
    });
  }

  Future<void> _markAsReceived(String id) async {
    final success = await NotificationApiService.markAsReceivedByAdmin(id);
    if (success) {
      _loadMessages();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Erreur lors du marquage'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _deleteMessage(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer définitivement ce message ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Annuler')),
          TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text('Supprimer')),
        ],
      ),
    );
    if (confirmed == true) {
      final result = await NotificationApiService.deleteMessage(id);
      if (result['success'] == true) {
        _loadMessages();
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Message supprimé')));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(result['error'] ?? 'Erreur'), backgroundColor: Colors.red));
      }
    }
  }

  String _formatDate(String? isoString) {
    if (isoString == null) return '';
    try {
      DateTime dt = DateTime.parse(isoString).add(const Duration(hours: 1));
      return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (_) { return isoString; }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Messages des utilisateurs'),
        backgroundColor: const Color(0xFF1A4D3E),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: _checkAuthAndLoad, tooltip: 'Actualiser')],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(_error!, textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[700])),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(onPressed: _checkAuthAndLoad, icon: const Icon(Icons.refresh), label: const Text('Réessayer')),
                ]))
              : _messages.isEmpty
                  ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.mail_outline, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text('Aucun message des utilisateurs', style: TextStyle(color: Colors.grey[600])),
                    ]))
                  : RefreshIndicator(
                      onRefresh: _loadMessages,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        itemBuilder: (context, index) {
                          final m = _messages[index];
                          final received = m['receivedByAdmin'] as bool? ?? false;
                          final dateStr = _formatDate(m['createdAt'] as String?);
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            color: received ? null : Colors.blue[50],
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: received ? Colors.grey[300] : AppTheme.primaryColor,
                                child: Icon(received ? Icons.done_all : Icons.mail, color: Colors.white),
                              ),
                              title: Text(m['subject'] as String? ?? 'Message', style: TextStyle(fontWeight: received ? FontWeight.normal : FontWeight.bold)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(m['message'] as String? ?? '', maxLines: 2, overflow: TextOverflow.ellipsis),
                                  const SizedBox(height: 4),
                                  Text('De: ${m['fromUserName'] ?? 'Utilisateur'} (${m['fromUserEmail'] ?? ''})', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                                  if (dateStr.isNotEmpty) Text(dateStr, style: TextStyle(fontSize: 11, color: Colors.grey[500])),
                                ],
                              ),
                              isThreeLine: true,
                              trailing: PopupMenuButton<String>(
                                onSelected: (value) async { if (value == 'delete') await _deleteMessage(m['_id'] as String); },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 20, color: Colors.red), SizedBox(width: 8), Text('Supprimer', style: TextStyle(color: Colors.red))])),
                                ],
                              ),
                              onTap: () {
                                if (!received) {
                                  _markAsReceived(m['_id'] as String);
                                } else {
                                  _showMessageDetail(m);
                                }
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }

  void _showMessageDetail(Map<String, dynamic> m) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(m['subject'] as String? ?? 'Message'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(m['message'] as String? ?? ''),
              const SizedBox(height: 16),
              Text('De: ${m['fromUserName'] ?? ''} (${m['fromUserEmail'] ?? ''})', style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            ],
          ),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Fermer'))],
      ),
    );
  }
}