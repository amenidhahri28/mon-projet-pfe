import 'package:flutter/material.dart';
import '../models/contenu_pedagogique.dart';
import '../services/content_service.dart';
import '../utils/app_theme.dart';
import 'edit_content_screen.dart';

class ContentManagementScreen extends StatefulWidget {
  const ContentManagementScreen({super.key});

  @override
  State<ContentManagementScreen> createState() => _ContentManagementScreenState();
}

class _ContentManagementScreenState extends State<ContentManagementScreen> {
  final ContentService _contentService = ContentService.instance;
  List<ContenuPedagogique> _contenus = [];
  bool _isLoading = true;
  String _selectedFilter = 'Tous';
  String _selectedType = 'Tous';

  final List<String> _filters = ['Tous', 'Publiés', 'Brouillons'];
  final List<String> _types = ['Tous', 'guide', 'article', 'video'];

  @override
  void initState() {
    super.initState();
    _loadContenus();
  }

  Future<void> _loadContenus() async {
    setState(() => _isLoading = true);
    final contenus = await _contentService.getAllContenus();
    setState(() {
      _contenus = contenus;
      _isLoading = false;
    });
  }

  Future<void> _deleteContenu(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce contenu ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _contentService.deleteContenu(id);
      _loadContenus();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Contenu supprimé avec succès')),
      );
    }
  }

  List<ContenuPedagogique> get _filteredContenus {
    var filtered = _contenus;

    if (_selectedFilter == 'Publiés') {
      filtered = filtered.where((c) => c.isPublished).toList();
    } else if (_selectedFilter == 'Brouillons') {
      filtered = filtered.where((c) => !c.isPublished).toList();
    }

    if (_selectedType != 'Tous') {
      filtered = filtered.where((c) => c.type == _selectedType).toList();
    }

    return filtered;
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'video':
        return Icons.video_library;
      case 'article':
        return Icons.article;
      case 'guide':
        return Icons.menu_book;
      default:
        return Icons.description;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Contenus'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditContentScreen(),
                ),
              );
              if (result == true) {
                _loadContenus();
              }
            },
            tooltip: 'Ajouter un contenu',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filtres
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.grey[100],
                  child: Column(
                    children: [
                      // Filtre par statut
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _filters.map((filter) {
                            final isSelected = _selectedFilter == filter;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: FilterChip(
                                label: Text(filter),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() => _selectedFilter = filter);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Filtre par type
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: _types.map((type) {
                            final isSelected = _selectedType == type;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 4),
                              child: FilterChip(
                                label: Text(type == 'Tous' ? 'Tous types' : type),
                                selected: isSelected,
                                onSelected: (selected) {
                                  setState(() => _selectedType = type);
                                },
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),
                ),
                // Liste des contenus
                Expanded(
                  child: _filteredContenus.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.inbox, size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'Aucun contenu trouvé',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const EditContentScreen(),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadContenus();
                                  }
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Ajouter un contenu'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredContenus.length,
                          itemBuilder: (context, index) {
                            final contenu = _filteredContenus[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: AppTheme.primaryColor.withOpacity(0.1),
                                  child: Icon(
                                    _getTypeIcon(contenu.type),
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                                title: Text(
                                  contenu.title,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      contenu.content.length > 100
                                          ? '${contenu.content.substring(0, 100)}...'
                                          : contenu.content,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: contenu.isPublished
                                                ? Colors.green.withOpacity(0.2)
                                                : Colors.orange.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            contenu.isPublished ? 'Publié' : 'Brouillon',
                                            style: TextStyle(
                                              color: contenu.isPublished
                                                  ? Colors.green[700]
                                                  : Colors.orange[700],
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          contenu.type,
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: PopupMenuButton(
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 20),
                                          SizedBox(width: 8),
                                          Text('Modifier'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete, size: 20, color: Colors.red),
                                          SizedBox(width: 8),
                                          Text('Supprimer', style: TextStyle(color: Colors.red)),
                                        ],
                                      ),
                                    ),
                                  ],
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      final result = await Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              EditContentScreen(contenu: contenu),
                                        ),
                                      );
                                      if (result == true) {
                                        _loadContenus();
                                      }
                                    } else if (value == 'delete') {
                                      _deleteContenu(contenu.id!);
                                    }
                                  },
                                ),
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





