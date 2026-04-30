import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Guide d\'utilisation'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Étapes d\'utilisation',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildStep(
              number: 1,
              title: 'Capturer ou importer une image',
              description:
                  'Utilisez la caméra pour prendre une photo de votre plante ou sélectionnez une image depuis votre galerie.',
            ),
            _buildStep(
              number: 2,
              title: 'Attendre l\'analyse',
              description:
                  'L\'application analysera l\'image pour identifier le problème. Cela peut prendre quelques secondes.',
            ),
            _buildStep(
              number: 3,
              title: 'Consulter les résultats',
              description:
                  'Consultez le diagnostic qui indique le nom du problème, son type et son niveau de gravité.',
            ),
            _buildStep(
              number: 4,
              title: 'Suivre les recommandations',
              description:
                  'Consultez les traitements recommandés, les conseils agricoles et les méthodes de prévention.',
            ),
            const SizedBox(height: 32),
            const Text(
              'Conseils pour une bonne photo',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildTip(
              icon: Icons.light_mode,
              title: 'Éclairage',
              description:
                  'Prenez la photo dans un endroit bien éclairé, de préférence en lumière naturelle.',
            ),
            _buildTip(
              icon: Icons.center_focus_strong,
              title: 'Focus',
              description:
                  'Assurez-vous que la plante soit nette et bien mise au point.',
            ),
            _buildTip(
              icon: Icons.crop,
              title: 'Cadrage',
              description:
                  'Cadrez la photo pour que la partie affectée de la plante soit clairement visible.',
            ),
            _buildTip(
              icon: Icons.photo_size_select_actual,
              title: 'Proximité',
              description:
                  'Approchez-vous suffisamment pour voir les détails, mais gardez une vue d\'ensemble.',
            ),
            _buildTip(
              icon: Icons.cleaning_services,
              title: 'Nettoyage',
              description:
                  'Nettoyez l\'objectif de la caméra avant de prendre la photo.',
            ),
            const SizedBox(height: 32),
            const Text(
              'FAQ',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildFAQ(
              question: 'L\'application fonctionne-t-elle hors ligne ?',
              answer:
                  'Oui, l\'application fonctionne principalement hors ligne. Les diagnostics sont stockés localement sur votre appareil.',
            ),
            _buildFAQ(
              question: 'Quelle est la précision du diagnostic ?',
              answer:
                  'La précision dépend de la qualité de l\'image et de la base de données. Pour des résultats optimaux, suivez les conseils pour une bonne photo.',
            ),
            _buildFAQ(
              question: 'Puis-je supprimer un diagnostic ?',
              answer:
                  'Oui, vous pouvez supprimer des diagnostics individuels ou tout l\'historique depuis la page Historique.',
            ),
            _buildFAQ(
              question: 'Comment puis-je contacter le support ?',
              answer:
                  'Vous pouvez nous contacter depuis la page Contact dans le menu principal.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep({
    required int number,
    required String title,
    required String description,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(
                color: AppTheme.primaryColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      color: Colors.grey[700],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTip({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: AppTheme.accentColor),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(description),
      ),
    );
  }

  Widget _buildFAQ({
    required String question,
    required String answer,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Text(
          question,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              answer,
              style: TextStyle(color: Colors.grey[700]),
            ),
          ),
        ],
      ),
    );
  }
}

