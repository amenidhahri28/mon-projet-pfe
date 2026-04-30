import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import 'capture_image_screen.dart';
import 'import_image_screen.dart';
import 'sqlite_view_page.dart';
import 'map_screen.dart';
import 'profile_screen.dart';
import 'settings_screen.dart';
import 'guide_screen.dart';
import 'about_screen.dart';
import 'faq_tutoriels_screen.dart';
import 'feedback_screen.dart';
import 'content_management_screen.dart';
import 'notification_management_screen.dart';
import 'center_management_screen.dart';
import 'user_notifications_screen.dart';
import 'admin_messages_screen.dart';
import 'weather_disease_risk_screen.dart';
import 'crop_health_score_screen.dart';
import 'personalized_recommendations_screen.dart';
import 'login_page.dart';
import 'pfe_demo_complete.dart';
import 'logout_screen.dart';
import '../services/auth_service.dart';
import '../services/content_service.dart';
import '../services/notification_service.dart';
import '../services/center_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  late TabController _tabController;
  bool _isAdmin = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _checkAdminStatus();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _checkAdminStatus() async {
    final user = await AuthService.getCurrentUser();
    final isAdmin = user?['role'] == 'admin' || user?['email'] == 'amenidhahri2@gmail.com';
    if (mounted && isAdmin != _isAdmin) {
      setState(() {
        _isAdmin = isAdmin;
        _tabController.dispose();
        _tabController = TabController(length: isAdmin ? 3 : 2, vsync: this);
      });
    } else if (mounted) {
      setState(() {
        _isAdmin = isAdmin;
      });
    }
  }

  Future<bool> _onWillPop() async {
    final shouldExit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quitter AgriSmart'),
        content: const Text('Êtes-vous sûr de vouloir quitter l\'application ?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Non')),
          TextButton(onPressed: () => Navigator.pop(context, true), style: TextButton.styleFrom(foregroundColor: Colors.red), child: const Text('Oui')),
        ],
      ),
    );
    return shouldExit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (!didPop && await _onWillPop()) {
          // L'application se ferme
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('AgriSmart', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22)),
          centerTitle: true,
          backgroundColor: AppTheme.primaryColor,
          elevation: 0,
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(48),
            child: Container(
              decoration: const BoxDecoration(
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: TabBar(
                controller: _tabController,
                indicator: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: Colors.white, width: 3)),
                ),
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                tabs: _isAdmin
                    ? const [
                        Tab(icon: Icon(Icons.camera_alt), text: 'DIAGNOSTIC'),
                        Tab(icon: Icon(Icons.apps), text: 'FONCTIONS'),
                        Tab(icon: Icon(Icons.admin_panel_settings), text: 'ADMIN'),
                      ]
                    : const [
                        Tab(icon: Icon(Icons.camera_alt), text: 'DIAGNOSTIC'),
                        Tab(icon: Icon(Icons.apps), text: 'FONCTIONS'),
                      ],
              ),
            ),
          ),
          actions: [
            PopupMenuButton<String>(
              icon: const CircleAvatar(
                radius: 18,
                backgroundColor: Colors.white,
                child: Icon(Icons.person, size: 20, color: AppTheme.primaryColor),
              ),
              offset: const Offset(0, 45),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              onSelected: (value) async {
                if (value == 'profile') {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const ProfileScreen()));
                } else if (value == 'logout') {
                  Navigator.push(context, MaterialPageRoute(builder: (_) => const LogoutScreen()));
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'profile',
                  child: Row(children: [Icon(Icons.person, size: 20, color: Colors.blue), SizedBox(width: 12), Text('Mon profil')]),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Row(children: [Icon(Icons.logout, size: 20, color: Colors.red), SizedBox(width: 12), Text('Déconnexion', style: TextStyle(color: Colors.red))]),
                ),
              ],
            ),
          ],
        ),
        body: TabBarView(
          controller: _tabController,
          children: _isAdmin
              ? [_buildDiagnosticTab(), _buildFeaturesTab(), _buildAdminTab()]
              : [_buildDiagnosticTab(), _buildFeaturesTab()],
        ),
      ),
    );
  }

  // ==================== ONGLET DIAGNOSTIC ====================
  Widget _buildDiagnosticTab() {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/plant_bg.jpg'),
          fit: BoxFit.cover,
          opacity: 0.20,
        ),
      ),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              const SizedBox(height: 16),
              _buildPhotoFrame(),
              const SizedBox(height: 24),
              _buildTipOfTheDay(),
              const SizedBox(height: 24),
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoFrame() {
    return TweenAnimationBuilder(
      duration: const Duration(milliseconds: 2000),
      tween: Tween<double>(begin: 0.98, end: 1.02),
      curve: Curves.easeInOut,
      builder: (context, double scale, child) {
        return Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.grey.shade50],
              ),
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.12),
                  blurRadius: 25,
                  offset: const Offset(0, 10),
                ),
              ],
              border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.3), width: 1.5),
            ),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.primaryColor.withValues(alpha: 0.15),
                        AppTheme.primaryColor.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppTheme.primaryColor.withValues(alpha: 0.4), width: 2),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.camera_alt, size: 55, color: AppTheme.primaryColor.withValues(alpha: 0.7)),
                          const SizedBox(height: 8),
                          const Text(
                            'PRÊT À PHOTOGRAPHIER',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1),
                          ),
                        ],
                      ),
                      Positioned(
                        bottom: 16,
                        right: 16,
                        child: TweenAnimationBuilder(
                          tween: Tween<double>(begin: 1.0, end: 1.2),
                          duration: const Duration(milliseconds: 1000),
                          curve: Curves.easeInOut,
                          builder: (context, double pulseScale, child) {
                            return Transform.scale(
                              scale: pulseScale,
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  shape: BoxShape.circle,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppTheme.primaryColor.withValues(alpha: 0.6),
                                      blurRadius: 12,
                                      spreadRadius: 2,
                                    ),
                                  ],
                                ),
                                child: const Icon(Icons.camera, size: 22, color: Colors.white),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.touch_app, size: 18, color: AppTheme.primaryColor),
                    const SizedBox(width: 8),
                    Text(
                      'Placez la plante dans le cadre',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppTheme.primaryColor),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTipChip('Bonne luminosité', Icons.wb_sunny),
                    const SizedBox(width: 8),
                    _buildTipChip('Cadrage net', Icons.center_focus_strong),
                    const SizedBox(width: 8),
                    _buildTipChip('Sans flou', Icons.blur_on),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildTipOfTheDay() {
    final List<Map<String, String>> tips = [
      {'title': '💧 Arrosage', 'content': 'Arrosez vos tomates le matin pour éviter le mildiou et favoriser l\'absorption des nutriments.'},
      {'title': '🌱 Compost', 'content': 'Ajoutez du compost à vos plantes chaque printemps pour enrichir naturellement le sol.'},
      {'title': '🐞 Insectes', 'content': 'Les coccinelles sont vos alliées ! Elles mangent les pucerons naturellement.'},
      {'title': '✂️ Taille', 'content': 'Taillez vos rosiers après la floraison pour favoriser une nouvelle pousse.'},
      {'title': '🌿 Paillage', 'content': 'Le paillage protège le sol, limite les mauvaises herbes et conserve l\'humidité.'},
      {'title': '🍅 Rotation', 'content': 'Pratiquez la rotation des cultures pour éviter l\'épuisement du sol.'},
    ];
    final int dayIndex = DateTime.now().day % tips.length;
    final tip = tips[dayIndex];

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [const Color(0xFF1A4D3E), const Color(0xFF2C6E5C)],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 15, offset: const Offset(0, 5))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(12)),
                child: const Icon(Icons.lightbulb, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Text(tip['title']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(20)),
                child: const Text('Astuce du jour', style: TextStyle(fontSize: 10, color: Colors.white70)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(tip['content']!, style: TextStyle(fontSize: 14, height: 1.5, color: Colors.white)),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 20, offset: const Offset(0, 8))],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CaptureImageScreen())),
              icon: const Icon(Icons.camera, color: Colors.white),
              label: const Text('Caméra', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 4,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ImportImageScreen())),
              icon: const Icon(Icons.photo_library, color: Colors.white),
              label: const Text('Galerie', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF57C00),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                elevation: 4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTipChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: AppTheme.primaryColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(20)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppTheme.primaryColor),
          const SizedBox(width: 4),
          Text(text, style: TextStyle(fontSize: 10, color: AppTheme.primaryColor, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // ==================== ONGLET FONCTIONNALITÉS (SANS CONTACT) ====================
  Widget _buildFeaturesTab() {
    final TextEditingController searchController = TextEditingController();
    String searchQuery = '';

    final List<Map<String, dynamic>> allFeatures = [
      {'icon': Icons.thermostat, 'title': 'Risque météo', 'subtitle': 'Prévisions maladies', 'color': Colors.redAccent, 'screen': const WeatherDiseaseRiskScreen()},
      {'icon': Icons.health_and_safety, 'title': 'Score santé', 'subtitle': 'État des cultures', 'color': Colors.green, 'screen': const CropHealthScoreScreen()},
      {'icon': Icons.recommend, 'title': 'Recommandations', 'subtitle': 'Conseils personnalisés', 'color': Colors.deepOrange, 'screen': const PersonalizedRecommendationsScreen()},
      {'icon': Icons.history, 'title': 'Historique', 'subtitle': 'Diagnostics passés', 'color': Colors.blue, 'screen': const SqliteViewPage()},
      {'icon': Icons.map, 'title': 'Carte agricole', 'subtitle': 'Centres à proximité', 'color': Colors.green.shade700, 'screen': const MapScreen()},
      {'icon': Icons.book, 'title': 'Guide', 'subtitle': 'Tutoriels & conseils', 'color': Colors.orange, 'screen': const GuideScreen()},
      {'icon': Icons.feedback, 'title': 'Feedback', 'subtitle': 'Votre avis compte', 'color': Colors.pink, 'screen': const FeedbackScreen()},
      {'icon': Icons.notifications, 'title': 'Notifications', 'subtitle': 'Alertes et rappels', 'color': Colors.brown, 'screen': const UserNotificationsScreen()},
      {'icon': Icons.help_outline, 'title': 'FAQ & Aide', 'subtitle': 'Questions fréquentes', 'color': Colors.indigo, 'screen': const FAQTutorielsScreen()},
      {'icon': Icons.settings, 'title': 'Paramètres', 'subtitle': 'Configuration', 'color': Colors.grey, 'screen': const SettingsScreen()},
      {'icon': Icons.info, 'title': 'À propos', 'subtitle': 'Version & crédits', 'color': Colors.purple, 'screen': const AboutScreen()},
    ];

    List<Map<String, dynamic>> getFilteredFeatures() {
      if (searchQuery.isEmpty) return allFeatures;
      return allFeatures.where((feature) {
        return feature['title'].toLowerCase().contains(searchQuery.toLowerCase()) ||
               feature['subtitle'].toLowerCase().contains(searchQuery.toLowerCase());
      }).toList();
    }

    return StatefulBuilder(
      builder: (context, setState) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🌱 Outils essentiels', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              const SizedBox(height: 8),
              const Text('Découvrez tous les services pour optimiser votre culture', style: TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 20),
              
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(30),
                  boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 15, offset: const Offset(0, 4))],
                ),
                child: TextField(
                  controller: searchController,
                  onChanged: (value) => setState(() => searchQuery = value),
                  decoration: InputDecoration(
                    hintText: 'Rechercher une fonctionnalité...',
                    hintStyle: const TextStyle(color: Colors.grey, fontSize: 15),
                    prefixIcon: const Icon(Icons.search, color: AppTheme.primaryColor, size: 24),
                    suffixIcon: searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, color: Colors.grey),
                            onPressed: () {
                              searchController.clear();
                              setState(() => searchQuery = '');
                            },
                          )
                        : null,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              
              if (getFilteredFeatures().isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(50),
                    child: Column(
                      children: [
                        Icon(Icons.search_off, size: 80, color: Colors.grey[400]),
                        const SizedBox(height: 20),
                        Text('Aucun résultat pour "$searchQuery"', style: TextStyle(fontSize: 18, color: Colors.grey[600])),
                      ],
                    ),
                  ),
                )
              else
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    childAspectRatio: 1.2,
                  ),
                  itemCount: getFilteredFeatures().length,
                  itemBuilder: (context, index) {
                    final feature = getFilteredFeatures()[index];
                    return _buildModernFeatureCard(
                      feature['icon'],
                      feature['title'],
                      feature['subtitle'],
                      feature['color'],
                      () => Navigator.push(context, MaterialPageRoute(builder: (_) => feature['screen'])),
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernFeatureCard(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    bool isPressed = false;
    return StatefulBuilder(
      builder: (context, setState) {
        return GestureDetector(
          onTapDown: (_) => setState(() => isPressed = true),
          onTapUp: (_) => setState(() => isPressed = false),
          onTapCancel: () => setState(() => isPressed = false),
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            transform: isPressed ? Matrix4.diagonal3Values(0.97, 0.97, 1.0) : Matrix4.identity(),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.white, Colors.grey.shade50],
              ),
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.08), blurRadius: 12, offset: const Offset(0, 4)),
                BoxShadow(color: color.withValues(alpha: 0.1), blurRadius: 20, offset: const Offset(0, 2)),
              ],
              border: Border.all(color: Colors.white, width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, size: 36, color: color),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // ==================== STATS ADMIN ====================
  Future<Map<String, int>> _getAdminStats() async {
    try {
      final contentService = ContentService.instance;
      final notificationService = NotificationService.instance;
      final centerService = CenterService.instance;
      
      final contenus = await contentService.getAllContenus();
      final notifications = await notificationService.getAllNotifications();
      final centres = await centerService.getAllCentres();
      
      return {
        'contenus': contenus.length,
        'notifications': notifications.length,
        'centres': centres.length,
        'messages': 0,
      };
    } catch (e) {
      return {
        'contenus': 0,
        'notifications': 0,
        'centres': 0,
        'messages': 0,
      };
    }
  }

  Widget _buildStatCardClickable({
    required IconData icon,
    required String title,
    required String value,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(15)),
                child: Icon(icon, color: color, size: 28),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  Text(title, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==================== ONGLET ADMIN ====================
  Widget _buildAdminTab() {
    return FutureBuilder<Map<String, int>>(
      future: _getAdminStats(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        
        final stats = snapshot.data ?? {
          'contenus': 0,
          'notifications': 0,
          'centres': 0,
          'messages': 0,
        };
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('🛡️ Administration', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppTheme.primaryColor)),
              const SizedBox(height: 8),
              const Text('Gérez le contenu, les notifications et les centres agricoles', style: TextStyle(fontSize: 14, color: Colors.grey)),
              const SizedBox(height: 24),
              
              Row(
                children: [
                  _buildStatCardClickable(
                    icon: Icons.article,
                    title: 'Contenus',
                    value: stats['contenus'].toString(),
                    color: Colors.deepPurple,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContentManagementScreen())),
                  ),
                  const SizedBox(width: 16),
                  _buildStatCardClickable(
                    icon: Icons.notifications_active,
                    title: 'Notifications',
                    value: stats['notifications'].toString(),
                    color: Colors.amber,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationManagementScreen())),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  _buildStatCardClickable(
                    icon: Icons.store,
                    title: 'Centres',
                    value: stats['centres'].toString(),
                    color: Colors.brown,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CenterManagementScreen())),
                  ),
                  const SizedBox(width: 16),
                  _buildStatCardClickable(
                    icon: Icons.mail,
                    title: 'Messages',
                    value: stats['messages'].toString(),
                    color: Colors.blueGrey,
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminMessagesScreen())),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              const Text('Actions rapides', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
            
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.1,
                children: [
                  _buildModernFeatureCard(Icons.article, 'Contenus', 'Gérer les articles', Colors.deepPurple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ContentManagementScreen()))),
                  _buildModernFeatureCard(Icons.notifications_active, 'Notifications', 'Envoyer des alertes', Colors.amber, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const NotificationManagementScreen()))),
                  _buildModernFeatureCard(Icons.store, 'Centres', 'Gérer les centres', Colors.brown, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CenterManagementScreen()))),
                  _buildModernFeatureCard(Icons.mail, 'Messages', 'Répondre aux users', Colors.blueGrey, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdminMessagesScreen()))),
                  _buildModernFeatureCard(Icons.school, 'Démo PFE', 'Base SQLite', Colors.purple, () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PfeDemoCompleteScreen()))),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}