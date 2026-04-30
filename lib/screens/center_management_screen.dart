import 'package:flutter/material.dart';
import '../models/centre_agricole.dart';
import '../services/center_service.dart';
import 'edit_center_screen.dart';
import 'map_screen.dart';

class CenterManagementScreen extends StatefulWidget {
  const CenterManagementScreen({super.key});

  @override
  State<CenterManagementScreen> createState() => _CenterManagementScreenState();
}

class _CenterManagementScreenState extends State<CenterManagementScreen> {
  final CenterService _centerService = CenterService.instance;
  List<CentreAgricole> _centres = [];
  bool _isLoading = true;
  String _selectedFilter = 'Tous';

  final List<String> _filters = ['Tous', 'Centre Agricole', 'Point de Vente'];

  @override
  void initState() {
    super.initState();
    _loadCentres();
  }

  Future<void> _loadCentres() async {
    setState(() => _isLoading = true);
    final centres = await _centerService.getAllCentres();
    setState(() {
      _centres = centres;
      _isLoading = false;
    });
  }

  Future<void> _deleteCentre(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce centre ?'),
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
      await _centerService.deleteCentre(id);
      _loadCentres();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Centre supprimé avec succès')),
      );
    }
  }

  List<CentreAgricole> get _filteredCentres {
    if (_selectedFilter == 'Tous') return _centres;
    return _centres.where((c) => c.type == _selectedFilter).toList();
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case 'Centre Agricole':
        return Colors.green;
      case 'Point de Vente':
        return Colors.blue;
      default:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case 'Centre Agricole':
        return Icons.agriculture;
      case 'Point de Vente':
        return Icons.store;
      default:
        return Icons.location_on;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Centres'),
        actions: [
          IconButton(
            icon: const Icon(Icons.map),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const MapScreen()),
              );
            },
            tooltip: 'Voir sur la carte',
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const EditCenterScreen(),
                ),
              );
              if (result == true) {
                _loadCentres();
              }
            },
            tooltip: 'Ajouter un centre',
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
                  child: SingleChildScrollView(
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
                ),
                // Statistiques
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.blue[50],
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatCard(
                        'Total',
                        '${_centres.length}',
                        Icons.location_on,
                        Colors.blue,
                      ),
                      _buildStatCard(
                        'Centres Agricoles',
                        '${_centres.where((c) => c.type == 'Centre Agricole').length}',
                        Icons.agriculture,
                        Colors.green,
                      ),
                      _buildStatCard(
                        'Points de Vente',
                        '${_centres.where((c) => c.type == 'Point de Vente').length}',
                        Icons.store,
                        Colors.orange,
                      ),
                    ],
                  ),
                ),
                // Liste des centres
                Expanded(
                  child: _filteredCentres.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.location_off,
                                  size: 64, color: Colors.grey[400]),
                              const SizedBox(height: 16),
                              Text(
                                'Aucun centre trouvé',
                                style: TextStyle(color: Colors.grey[600]),
                              ),
                              const SizedBox(height: 8),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  final result = await Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const EditCenterScreen(),
                                    ),
                                  );
                                  if (result == true) {
                                    _loadCentres();
                                  }
                                },
                                icon: const Icon(Icons.add),
                                label: const Text('Ajouter un centre'),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _filteredCentres.length,
                          itemBuilder: (context, index) {
                            final centre = _filteredCentres[index];
                            final typeColor = _getTypeColor(centre.type);
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: typeColor.withOpacity(0.2),
                                  child: Icon(
                                    _getTypeIcon(centre.type),
                                    color: typeColor,
                                  ),
                                ),
                                title: Text(
                                  centre.name,
                                  style: const TextStyle(fontWeight: FontWeight.bold),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    if (centre.address != null)
                                      Row(
                                        children: [
                                          Icon(Icons.location_on,
                                              size: 14, color: Colors.grey[600]),
                                          const SizedBox(width: 4),
                                          Expanded(
                                            child: Text(
                                              centre.address!,
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 12,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    const SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: typeColor.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(
                                            centre.type,
                                            style: TextStyle(
                                              color: typeColor,
                                              fontSize: 10,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Row(
                                          children: [
                                            Icon(Icons.visibility,
                                                size: 12, color: Colors.grey[600]),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${centre.visitCount}',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(width: 8),
                                        Row(
                                          children: [
                                            Icon(Icons.touch_app,
                                                size: 12, color: Colors.grey[600]),
                                            const SizedBox(width: 4),
                                            Text(
                                              '${centre.interactionCount}',
                                              style: TextStyle(
                                                color: Colors.grey[600],
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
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
                                          Text('Supprimer',
                                              style: TextStyle(color: Colors.red)),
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
                                              EditCenterScreen(centre: centre),
                                        ),
                                      );
                                      if (result == true) {
                                        _loadCentres();
                                      }
                                    } else if (value == 'delete') {
                                      _deleteCentre(centre.id!);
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

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}





