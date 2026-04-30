import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/center_service.dart';
import '../models/centre_agricole.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  List<CentreAgricole> _centres = [];
  bool _isLoading = true;
  LatLng? _currentPosition;

  final LatLng _initialPosition = const LatLng(36.8065, 10.1815);

  // Filtres
  bool _showCentresAgricoles = true;
  bool _showPointsDeVente = true;

  @override
  void initState() {
    super.initState();
    _loadCentres();
    _getCurrentLocation();
  }

  Future<void> _loadCentres() async {
    setState(() => _isLoading = true);
    try {
      final centres = await CenterService.instance.getAllCentres();
      setState(() {
        _centres = centres;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return;
      }
      Position position = await Geolocator.getCurrentPosition();
      setState(() {
        _currentPosition = LatLng(position.latitude, position.longitude);
      });
      _mapController.move(_currentPosition!, 13);
    } catch (e) {
      print('Erreur de géolocalisation: $e');
    }
  }

  List<Marker> get _markers {
    List<Marker> markers = [];
    for (var centre in _centres) {
      if (centre.type == 'Centre Agricole' && !_showCentresAgricoles) continue;
      if (centre.type == 'Point de Vente' && !_showPointsDeVente) continue;
      markers.add(
        Marker(
          point: LatLng(centre.latitude, centre.longitude),
          width: 40,
          height: 40,
          child: GestureDetector(
            onTap: () => _showCentreDetails(centre),
            child: Container(
              decoration: BoxDecoration(
                color: centre.type == 'Centre Agricole' ? Colors.green : Colors.orange,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.3), blurRadius: 5)],
              ),
              child: Icon(
                centre.type == 'Centre Agricole' ? Icons.agriculture : Icons.store,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      );
    }
    return markers;
  }

  void _showCentreDetails(CentreAgricole centre) async {
    if (centre.id != null) {
      await CenterService.instance.incrementVisitCount(centre.id!);
    }

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    centre.type == 'Centre Agricole' ? Icons.agriculture : Icons.store,
                    color: centre.type == 'Centre Agricole' ? Colors.green : Colors.orange,
                    size: 30,
                  ),
                  const SizedBox(width: 10),
                  Expanded(child: Text(centre.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold))),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: centre.type == 'Centre Agricole' ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  centre.type,
                  style: TextStyle(
                    color: centre.type == 'Centre Agricole' ? Colors.green[800] : Colors.orange[800],
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 15),
              if (centre.address != null && centre.address!.isNotEmpty) ...[
                Row(children: [const Icon(Icons.location_on, size: 20, color: Colors.grey), const SizedBox(width: 10), Expanded(child: Text(centre.address!))]),
                const SizedBox(height: 10),
              ],
              if (centre.phone != null && centre.phone!.isNotEmpty) ...[
                InkWell(
                  onTap: () => _launchUrl('tel:${centre.phone}'),
                  child: Row(children: [const Icon(Icons.phone, size: 20, color: Colors.green), const SizedBox(width: 10), Text(centre.phone!)]),
                ),
                const SizedBox(height: 10),
              ],
              if (centre.email != null && centre.email!.isNotEmpty) ...[
                InkWell(
                  onTap: () => _launchUrl('mailto:${centre.email}'),
                  child: Row(children: [const Icon(Icons.email, size: 20, color: Colors.green), const SizedBox(width: 10), Text(centre.email!)]),
                ),
                const SizedBox(height: 10),
              ],
              if (centre.description != null && centre.description!.isNotEmpty) ...[
                const Divider(),
                Text(centre.description!, style: const TextStyle(fontSize: 14)),
                const SizedBox(height: 10),
              ],
              Row(
                children: [
                  _buildStatChip(Icons.visibility, '${centre.visitCount} visites'),
                  const SizedBox(width: 10),
                  _buildStatChip(Icons.touch_app, '${centre.interactionCount} interactions'),
                ],
              ),
              // SUPPRESSION DU BOUTON ITINÉRAIRE
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(20)),
      child: Row(children: [Icon(icon, size: 16, color: Colors.grey[600]), const SizedBox(width: 5), Text(label, style: TextStyle(color: Colors.grey[600], fontSize: 12))]),
    );
  }

  Future<void> _launchUrl(String url) async {
    try {
      final Uri uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Impossible d\'ouvrir : $url')));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erreur : $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Carte Agricole'),
        backgroundColor: Colors.green,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadCentres, tooltip: 'Actualiser'),
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: _currentPosition != null ? () => _mapController.move(_currentPosition!, 13) : _getCurrentLocation,
            tooltip: 'Ma position',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(initialCenter: _currentPosition ?? _initialPosition, initialZoom: 12),
                  children: [
                    TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', userAgentPackageName: 'com.example.agri_smart'),
                    MarkerLayer(markers: _markers),
                    if (_currentPosition != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _currentPosition!,
                            width: 30,
                            height: 30,
                            child: Container(
                              decoration: BoxDecoration(color: Colors.blue, shape: BoxShape.circle, border: Border.all(color: Colors.white, width: 2)),
                              child: const Icon(Icons.my_location, color: Colors.white, size: 18),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: Card(
                    elevation: 4,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Filtres', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          const Divider(),
                          _buildFilterCheckbox(label: 'Centres Agricoles', value: _showCentresAgricoles, onChanged: (v) => setState(() => _showCentresAgricoles = v), color: Colors.green),
                          const SizedBox(height: 8),
                          _buildFilterCheckbox(label: 'Points de Vente', value: _showPointsDeVente, onChanged: (v) => setState(() => _showPointsDeVente = v), color: Colors.orange),
                        ],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 20,
                  left: 16,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4)]),
                    child: Text('${_markers.length} centres affichés', style: const TextStyle(fontSize: 12)),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFilterCheckbox({required String label, required bool value, required Function(bool) onChanged, required Color color}) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Row(
        children: [
          Icon(value ? Icons.check_box : Icons.check_box_outline_blank, color: color, size: 20),
          const SizedBox(width: 8),
          Container(width: 12, height: 12, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
}