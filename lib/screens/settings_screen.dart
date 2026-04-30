import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/storage_service.dart';
import '../services/database_service.dart';
import '../utils/constants.dart';
import '../utils/app_theme.dart';
import '../providers/theme_provider.dart';
import 'home_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final StorageService _storageService = StorageService.instance;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    // Pas besoin de charger la langue car on reste en français
  }

  Future<void> _saveDarkMode(bool isDark) async {
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    await themeProvider.setDarkMode(isDark);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isDark ? 'Mode sombre activé' : 'Mode clair activé'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _resetData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la réinitialisation'),
        content: const Text(
          'Êtes-vous sûr de vouloir réinitialiser toutes les données locales ? '
          'Cette action supprimera votre profil et l\'historique des diagnostics.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Réinitialiser'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _storageService.clearAll();
      final databaseService = DatabaseService.instance;
      await databaseService.deleteAllDiagnostics();
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const HomeScreen()),
        (route) => false,
      );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Données réinitialisées')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: ListView(
        children: [
          // Mode clair / sombre
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, _) {
              return Card(
                margin: const EdgeInsets.all(12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: SwitchListTile(
                  secondary: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.dark_mode, color: AppTheme.primaryColor),
                  ),
                  title: const Text('Mode sombre', style: TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: const Text('Activer le thème sombre'),
                  value: themeProvider.isDarkMode,
                  onChanged: _saveDarkMode,
                  activeThumbColor: AppTheme.primaryColor,
                ),
              );
            },
          ),
          // Réinitialisation
          Card(
            margin: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.restore, color: Colors.red),
              ),
              title: const Text(
                'Réinitialiser les données',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.red),
              ),
              subtitle: const Text('Supprimer toutes les données locales'),
              onTap: _resetData,
            ),
          ),
          // Informations sur l'application
          Card(
            margin: const EdgeInsets.all(12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.info, color: AppTheme.primaryColor),
              ),
              title: const Text('Version', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text('${AppConstants.appName} ${AppConstants.appVersion}'),
            ),
          ),
        ],
      ),
    );
  }
}