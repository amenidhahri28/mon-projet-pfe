import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class PersonalizedRecommendationsScreen extends StatefulWidget {
  const PersonalizedRecommendationsScreen({super.key});

  @override
  State<PersonalizedRecommendationsScreen> createState() => _PersonalizedRecommendationsScreenState();
}

class _PersonalizedRecommendationsScreenState extends State<PersonalizedRecommendationsScreen> {
  String _selectedCrop = 'wheat';
  String _selectedStage = 'vegetative';
  String _selectedGoal = 'yield';
  List<String> _recommendations = [];

  final Map<String, String> _texts = {
    'title': 'Recommandations personnalisées',
    'subtitle': 'Recevez des conseils adaptés à votre culture et à vos objectifs.',
    'crop': 'Culture',
    'stage': 'Stade de développement',
    'goal': 'Objectif principal',
    'crop_wheat': 'Blé',
    'crop_olive': 'Olivier',
    'crop_tomato': 'Tomate',
    'crop_citrus': 'Agrumes',
    'crop_potato': 'Pomme de terre',
    'crop_vine': 'Vigne',
    'stage_vegetative': 'Végétatif',
    'stage_flowering': 'Floraison',
    'stage_fruiting': 'Fructification',
    'goal_yield': 'Maximiser le rendement',
    'goal_quality': 'Améliorer la qualité',
    'goal_sustainability': 'Durabilité / économie d\'intrants',
    'generate': 'Générer les recommandations',
    'noData': 'Aucune recommandation générée pour le moment.',
  };

  String _t(String key) => _texts[key] ?? key;

  void _buildRecommendations() {
    final List<String> recs = [];

    if (_selectedCrop == 'wheat') {
      if (_selectedStage == 'vegetative') {
        recs.addAll([
          'Surveillez les mauvaises herbes précocement et utilisez un désherbage ciblé.',
          'Assurez une fertilisation azotée fractionnée pour soutenir la croissance.',
        ]);
      } else if (_selectedStage == 'flowering') {
        recs.add('Réduisez le stress hydrique pendant la floraison.');
      } else if (_selectedStage == 'fruiting') {
        recs.add('Surveillez les maladies des épis pendant la maturation.');
      }
    } else if (_selectedCrop == 'olive') {
      recs.add('Taillez les arbres pour améliorer l\'aération et réduire les risques de maladie.');
      if (_selectedStage == 'flowering') {
        recs.add('Appliquez un traitement contre la mouche de l\'olive si nécessaire.');
      }
    } else if (_selectedCrop == 'tomato') {
      recs.add('Surveillez l\'humidité des feuilles pour limiter le mildiou.');
      if (_selectedStage == 'fruiting') {
        recs.add('Apportez du calcium pour éviter la pourriture apicale.');
      }
    } else if (_selectedCrop == 'citrus') {
      recs.add('Surveillez la présence de taches sur les fruits et les feuilles (tavelure, alternariose).');
      if (_selectedGoal == 'quality') {
        recs.add('Apportez du magnésium et du zinc pour améliorer la qualité des fruits.');
      }
    } else if (_selectedCrop == 'potato') {
      recs.add('Protégez contre le mildiou de la pomme de terre en évitant l\'humidité prolongée sur le feuillage.');
      if (_selectedStage == 'vegetative') {
        recs.add('Buttez les plants pour favoriser le développement des tubercules.');
      }
    } else if (_selectedCrop == 'vine') {
      recs.add('Surveillez l\'oïdium et le mildiou de la vigne, surtout en période humide.');
      if (_selectedGoal == 'quality') {
        recs.add('Réduisez les rendements pour améliorer la qualité des raisins.');
      }
    }

    if (_selectedGoal == 'sustainability') {
      recs.add('Privilégiez les produits homologués à faible impact environnemental.');
      recs.add('Utilisez des engrais organiques et pratiquez la rotation des cultures.');
    } else if (_selectedGoal == 'quality') {
      recs.add('Ajustez la fertilisation pour privilégier la qualité plutôt que seulement le volume.');
    } else if (_selectedGoal == 'yield') {
      recs.add('Optimisez l\'irrigation et la fertilisation pour maximiser la production.');
    }

    setState(() {
      _recommendations = recs;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_t('title')),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: SingleChildScrollView(  // ← évite tout débordement vertical
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(_t('subtitle'), style: const TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 24),
            _buildDropdownCard(
              label: _t('crop'),
              value: _selectedCrop,
              items: [
                DropdownMenuItem(value: 'wheat', child: Text(_t('crop_wheat'))),
                DropdownMenuItem(value: 'olive', child: Text(_t('crop_olive'))),
                DropdownMenuItem(value: 'tomato', child: Text(_t('crop_tomato'))),
                DropdownMenuItem(value: 'citrus', child: Text(_t('crop_citrus'))),
                DropdownMenuItem(value: 'potato', child: Text(_t('crop_potato'))),
                DropdownMenuItem(value: 'vine', child: Text(_t('crop_vine'))),
              ],
              onChanged: (v) { if (v != null) setState(() => _selectedCrop = v); },
            ),
            const SizedBox(height: 12),
            _buildDropdownCard(
              label: _t('stage'),
              value: _selectedStage,
              items: [
                DropdownMenuItem(value: 'vegetative', child: Text(_t('stage_vegetative'))),
                DropdownMenuItem(value: 'flowering', child: Text(_t('stage_flowering'))),
                DropdownMenuItem(value: 'fruiting', child: Text(_t('stage_fruiting'))),
              ],
              onChanged: (v) { if (v != null) setState(() => _selectedStage = v); },
            ),
            const SizedBox(height: 12),
            _buildDropdownCard(
              label: _t('goal'),
              value: _selectedGoal,
              items: [
                DropdownMenuItem(value: 'yield', child: Text(_t('goal_yield'))),
                DropdownMenuItem(value: 'quality', child: Text(_t('goal_quality'))),
                DropdownMenuItem(value: 'sustainability', child: Text(_t('goal_sustainability'))),
              ],
              onChanged: (v) { if (v != null) setState(() => _selectedGoal = v); },
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _buildRecommendations,
              icon: const Icon(Icons.recommend),
              label: Text(_t('generate')),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 24),
            _buildRecommendationList(),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdownCard({
    required String label,
    required String value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButton<String>(
              value: value,
              isExpanded: true,
              onChanged: onChanged,
              items: items,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecommendationList() {
    if (_recommendations.isEmpty) {
      return Text(_t('noData'), style: const TextStyle(color: Colors.grey));
    }
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(), // ← clé pour éviter l'overflow
      itemCount: _recommendations.length,
      separatorBuilder: (_, __) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        return Card(
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(Icons.check_circle, size: 20, color: AppTheme.primaryColor),
                const SizedBox(width: 12),
                Expanded(child: Text(_recommendations[index], style: const TextStyle(height: 1.4))),
              ],
            ),
          ),
        );
      },
    );
  }
}