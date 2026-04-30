import 'package:flutter/material.dart';
import '../models/plant_disease.dart';
import '../utils/app_theme.dart';

class ResultScreen extends StatelessWidget {
  final PlantDisease disease;

  const ResultScreen({super.key, required this.disease});

  @override
  Widget build(BuildContext context) {
    final bool isHealthy = disease.type == 'sain';
    final Color confidenceColor = _getConfidenceColor(disease.confidence);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Résultat du diagnostic'),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(isHealthy),
            const SizedBox(height: 16),
            _buildDiseaseNameCard(isHealthy),
            const SizedBox(height: 16),
            _buildConfidenceCard(confidenceColor),
            const SizedBox(height: 16),
            // Gravité : uniquement si maladie
            if (!isHealthy) ...[
              _buildSeverityCard(),
              const SizedBox(height: 16),
            ],
            _buildTreatmentCard(isHealthy),
            const SizedBox(height: 16),
            _buildRecommendationsCard(isHealthy),
            const SizedBox(height: 16),
            _buildPreventionCard(isHealthy),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(bool isHealthy) {
    return Center(
      child: Column(
        children: [
          Icon(
            isHealthy ? Icons.health_and_safety : Icons.warning,
            size: 80,
            color: isHealthy ? Colors.green : Colors.orange,
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            decoration: BoxDecoration(
              color: isHealthy ? Colors.green[100] : Colors.orange[100],
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              isHealthy ? '🟢 PLANTE SAINE' : '⚠️ MALADIE DÉTECTÉE',
              style: TextStyle(
                color: isHealthy ? Colors.green[800] : Colors.orange[800],
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseNameCard(bool isHealthy) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Center(
          child: Text(
            isHealthy ? 'Aucune maladie détectée' : disease.name.replaceAll('_', ' '),
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }

  Widget _buildConfidenceCard(Color confidenceColor) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📊 Confiance du diagnostic', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: disease.confidence,
              backgroundColor: Colors.grey[300],
              color: confidenceColor,
              minHeight: 10,
            ),
            const SizedBox(height: 8),
            Text(
              '${(disease.confidence * 100).toStringAsFixed(1)}%',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: confidenceColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSeverityCard() {
    Color severityColor = _getSeverityColor(disease.severity);
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('⚠️ Niveau de gravité', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: severityColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: severityColor),
              ),
              child: Text(disease.severity, style: TextStyle(color: severityColor, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTreatmentCard(bool isHealthy) {
    final String text = isHealthy
        ? '✅ Aucun traitement nécessaire. Votre plante est en bonne santé.'
        : (disease.treatment.isNotEmpty ? disease.treatment : 'Aucun traitement spécifique.');
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('💊 Traitement recommandé', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(text),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationsCard(bool isHealthy) {
    String text;
    if (isHealthy) {
      text = 'Votre plante est en bonne santé. Continuez les bons gestes :\n• Arrosage adapté\n• Exposition lumineuse suffisante\n• Surveillance régulière';
    } else {
      text = disease.recommendations.isNotEmpty ? disease.recommendations : 'Surveillez l’évolution et appliquez le traitement recommandé.';
    }
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('📋 Recommandations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(text),
          ],
        ),
      ),
    );
  }

  Widget _buildPreventionCard(bool isHealthy) {
    String text;
    if (isHealthy) {
      text = 'Pour maintenir votre plante en bonne santé :\n• Évitez l’excès d’eau\n• Nettoyez les feuilles régulièrement\n• Isolez les nouvelles plantes';
    } else {
      text = disease.prevention.isNotEmpty ? disease.prevention : 'Inspectez régulièrement vos plantes et maintenez une bonne hygiène de culture.';
    }
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('🛡️ Prévention', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            Text(text),
          ],
        ),
      ),
    );
  }

  Color _getConfidenceColor(double confidence) {
    if (confidence >= 0.7) return Colors.green;
    if (confidence >= 0.5) return Colors.orange;
    return Colors.red;
  }

  Color _getSeverityColor(String severity) {
    switch (severity.toLowerCase()) {
      case 'faible': return Colors.green;
      case 'moyenne': return Colors.orange;
      case 'élevée': return Colors.red;
      default: return Colors.grey;
    }
  }
}