import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class CropHealthScoreScreen extends StatefulWidget {
  const CropHealthScoreScreen({super.key});

  @override
  State<CropHealthScoreScreen> createState() => _CropHealthScoreScreenState();
}

class _CropHealthScoreScreenState extends State<CropHealthScoreScreen> {
  double _growth = 70;
  double _leafColor = 70;
  double _stress = 20;
  double _healthScore = 0;

  final Map<String, String> _texts = {
    'title': 'Score santé de la culture',
    'subtitle': 'Évaluez rapidement l\'état de santé global de votre culture.',
    'growth': 'Croissance (taille, densité)',
    'leafColor': 'Couleur des feuilles',
    'stress': 'Stress (sécheresse, parasites)',
    'calculate': 'Calculer le score',
    'scoreLabel': 'Score de santé',
    'excellent': 'Excellent',
    'good': 'Bon',
    'average': 'Moyen',
    'poor': 'Faible',
    'adviceExcellent': 'Votre culture est en excellent état. Maintenez les bonnes pratiques actuelles.',
    'adviceGood': 'L\'état est bon. Quelques ajustements peuvent encore optimiser la production.',
    'adviceAverage': 'État moyen : vérifiez l\'irrigation, la fertilisation et la présence de maladies.',
    'advicePoor': 'État faible : un diagnostic plus détaillé et une intervention rapide sont recommandés.',
  };

  String _t(String key) => _texts[key] ?? key;

  void _computeHealth() {
    final growthFactor = _growth / 100;
    final colorFactor = _leafColor / 100;
    final stressFactor = 1 - (_stress / 100);
    final score = (growthFactor * 0.4 + colorFactor * 0.4 + stressFactor * 0.2) * 100;

    setState(() {
      _healthScore = score;
    });
  }

  String _healthLabelKey() {
    if (_healthScore >= 80) return 'excellent';
    if (_healthScore >= 65) return 'good';
    if (_healthScore >= 45) return 'average';
    return 'poor';
  }

  @override
  Widget build(BuildContext context) {
    final labelKey = _healthLabelKey();

    return Scaffold(
      appBar: AppBar(
        title: Text(_t('title')),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              _t('subtitle'),
              style: const TextStyle(fontSize: 14, color: Colors.grey),
            ),
            const SizedBox(height: 24),
            
            _buildSliderCard(
              label: _t('growth'),
              value: _growth,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _growth = v),
            ),
            const SizedBox(height: 12),
            
            _buildSliderCard(
              label: _t('leafColor'),
              value: _leafColor,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _leafColor = v),
            ),
            const SizedBox(height: 12),
            
            _buildSliderCard(
              label: _t('stress'),
              value: _stress,
              min: 0,
              max: 100,
              onChanged: (v) => setState(() => _stress = v),
            ),
            const SizedBox(height: 24),
            
            ElevatedButton.icon(
              onPressed: _computeHealth,
              icon: const Icon(Icons.health_and_safety),
              label: Text(_t('calculate')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            
            if (_healthScore > 0) _buildResultCard(labelKey),
          ],
        ),
      ),
    );
  }

  Widget _buildSliderCard({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('${value.toStringAsFixed(0)} / 100', style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: (max - min).toInt(),
              label: value.toStringAsFixed(0),
              onChanged: onChanged,
              activeColor: AppTheme.primaryColor,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultCard(String labelKey) {
    Color color;
    if (labelKey == 'excellent') {
      color = Colors.green;
    } else if (labelKey == 'good') {
      color = Colors.lightGreen;
    } else if (labelKey == 'average') {
      color = Colors.orange;
    } else {
      color = Colors.red;
    }

    return Card(
      color: color.withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.eco, color: color),
                const SizedBox(width: 8),
                Text(
                  _t('scoreLabel'),
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${_healthScore.toStringAsFixed(0)} / 100 - ${_t(labelKey)}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            Text(
              _t('advice${labelKey[0].toUpperCase()}${labelKey.substring(1)}'),
              style: const TextStyle(fontSize: 14, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}