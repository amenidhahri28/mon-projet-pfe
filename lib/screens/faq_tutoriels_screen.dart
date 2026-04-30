import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/faq.dart';
import '../models/tutoriel.dart';
import '../services/content_service.dart';
import '../utils/app_theme.dart';

class FAQTutorielsScreen extends StatefulWidget {
  const FAQTutorielsScreen({super.key});

  @override
  State<FAQTutorielsScreen> createState() => _FAQTutorielsScreenState();
}

class _FAQTutorielsScreenState extends State<FAQTutorielsScreen>
    with SingleTickerProviderStateMixin {
  final ContentService _contentService = ContentService.instance;
  late TabController _tabController;

  List<FAQ> _faqs = [];
  List<Tutoriel> _tutoriels = [];
  bool _isLoading = true;
  String _selectedCategory = 'Tous';

  final List<String> _categories = ['Tous', 'Photo'];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final faqs = await _contentService.getAllFAQs();
    final tutoriels = await _contentService.getAllTutoriels();

    // Si aucune donnée, créer des exemples
    if (faqs.isEmpty) {
      await _createDefaultFAQs();
      final newFaqs = await _contentService.getAllFAQs();
      setState(() => _faqs = newFaqs);
    } else {
      setState(() => _faqs = faqs);
    }

    // Supprimer tous les tutoriels vidéo existants pour ne garder que les FAQ
    if (tutoriels.isNotEmpty) {
      await _contentService.deleteAllTutoriels();
    }
    setState(() => _tutoriels = []);

    setState(() => _isLoading = false);
  }

  Future<void> _createDefaultFAQs() async {
    final now = DateTime.now();
    
    // Garder seulement la FAQ sur comment prendre une photo
    await _contentService.insertFAQ(FAQ(
      question: 'Comment bien prendre une photo pour le diagnostic IA ?',
      answer: 'Pour obtenir les meilleurs résultats :\n'
          '• Utilisez un éclairage naturel et uniforme\n'
          '• Assurez-vous que la plante soit nette et bien mise au point\n'
          '• Cadrez la photo pour que la partie affectée soit clairement visible\n'
          '• Évitez les ombres et les reflets\n'
          '• Prenez la photo à une distance optimale (ni trop près, ni trop loin)',
      category: 'Photo',
      createdAt: now,
    ));
  }

  Future<void> _createDefaultTutoriels() async {
    final now = DateTime.now();

    // Garder seulement le tutoriel sur comment prendre une photo
    await _contentService.insertTutoriel(Tutoriel(
      title: 'Comment bien photographier une plante malade',
      description: 'Apprenez les techniques essentielles pour prendre une photo de qualité qui permettra à l\'IA de diagnostiquer efficacement.',
      videoUrl: 'https://www.youtube.com/watch?v=example1', // URL d'exemple
      thumbnailUrl: null,
      category: 'Photo',
      duration: 180, // 3 minutes
      createdAt: now,
    ));
  }

  List<FAQ> get _filteredFAQs {
    if (_selectedCategory == 'Tous') return _faqs;
    return _faqs
        .where((faq) => faq.category == _selectedCategory)
        .toList();
  }

  List<Tutoriel> get _filteredTutoriels {
    if (_selectedCategory == 'Tous') return _tutoriels;
    return _tutoriels
        .where((tutoriel) => tutoriel.category == _selectedCategory)
        .toList();
  }

  Future<void> _launchVideo(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible d\'ouvrir la vidéo')),
      );
    }
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes}m ${secs}s';
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FAQ & Tutoriels'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'FAQ', icon: Icon(Icons.help_outline)),
            Tab(text: 'Tutoriels', icon: Icon(Icons.video_library)),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Filtre par catégorie
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  height: 50,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: FilterChip(
                          label: Text(category),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() => _selectedCategory = category);
                          },
                        ),
                      );
                    },
                  ),
                ),
                // Contenu
                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildFAQTab(),
                      _buildTutorielsTab(),
                    ],
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildFAQTab() {
    final filteredFAQs = _filteredFAQs;

    if (filteredFAQs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.help_outline, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Aucune FAQ dans cette catégorie',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredFAQs.length,
      itemBuilder: (context, index) {
        final faq = filteredFAQs[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: ExpansionTile(
            title: Text(
              faq.question,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  faq.answer,
                  style: TextStyle(color: Colors.grey[700], height: 1.5),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTutorielsTab() {
    final filteredTutoriels = _filteredTutoriels;

    if (filteredTutoriels.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.video_library, size: 64, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'Aucun tutoriel dans cette catégorie',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: filteredTutoriels.length,
      itemBuilder: (context, index) {
        final tutoriel = filteredTutoriels[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: InkWell(
            onTap: () => _launchVideo(tutoriel.videoUrl),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    width: 120,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.play_circle_filled,
                      size: 50,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          tutoriel.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tutoriel.description,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 12,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.access_time, size: 14, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Text(
                              _formatDuration(tutoriel.duration),
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.accentColor.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                tutoriel.category,
                                style: TextStyle(
                                  color: AppTheme.accentColor,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

