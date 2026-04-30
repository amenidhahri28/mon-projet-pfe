import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../utils/app_theme.dart';
import '../providers/theme_provider.dart';

class PersonalizedRecommendationsScreen extends StatefulWidget {
  const PersonalizedRecommendationsScreen({super.key});

  @override
  State<PersonalizedRecommendationsScreen> createState() =>
      _PersonalizedRecommendationsScreenState();
}

class _PersonalizedRecommendationsScreenState
    extends State<PersonalizedRecommendationsScreen> {
  String _selectedCrop = 'wheat';
  String _selectedStage = 'vegetative';
  String _selectedGoal = 'yield';

  List<String> _recommendations = [];

  static const Map<String, Map<String, String>> _texts = {
    'fr': {
      'title': 'Recommandations personnalisées',
      'subtitle':
          'Recevez des conseils adaptés à votre culture et à vos objectifs.',
      'language': 'Langue',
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
      'goal_sustainability': 'Durabilité / économie d’intrants',
      'generate': 'Générer les recommandations',
      'noData': 'Aucune recommandation générée pour le moment.',
    },
    'ar': {
      'title': 'توصيات مخصصة للمزارع',
      'subtitle':
          'احصل على نصائح ملائمة للمحصول ومرحلة النمو وأهدافك الإنتاجية.',
      'language': 'اللغة',
      'crop': 'نوع المحصول',
      'stage': 'مرحلة النمو',
      'goal': 'الهدف الرئيسي',
      'crop_wheat': 'قمح',
      'crop_olive': 'زيتون',
      'crop_tomato': 'طماطم',
      'crop_citrus': 'حمضيات',
      'crop_potato': 'بطاطا',
      'crop_vine': 'عنب',
      'stage_vegetative': 'مرحلة النمو الخضري',
      'stage_flowering': 'مرحلة الإزهار',
      'stage_fruiting': 'مرحلة الإثمار',
      'goal_yield': 'زيادة الغلة',
      'goal_quality': 'تحسين الجودة',
      'goal_sustainability': 'استدامة / تقليل المدخلات',
      'generate': 'إنشاء التوصيات',
      'noData': 'لم يتم إنشاء أي توصيات بعد.',
    },
    'en': {
      'title': 'Personalized recommendations',
      'subtitle':
          'Get advice tailored to your crop and objectives.',
      'language': 'Language',
      'crop': 'Crop',
      'stage': 'Growth stage',
      'goal': 'Main objective',
      'crop_wheat': 'Wheat',
      'crop_olive': 'Olive',
      'crop_tomato': 'Tomato',
      'crop_citrus': 'Citrus',
      'crop_potato': 'Potato',
      'crop_vine': 'Vineyard',
      'stage_vegetative': 'Vegetative',
      'stage_flowering': 'Flowering',
      'stage_fruiting': 'Fruiting',
      'goal_yield': 'Maximize yield',
      'goal_quality': 'Improve quality',
      'goal_sustainability': 'Sustainability / input savings',
      'generate': 'Generate recommendations',
      'noData': 'No recommendations generated yet.',
    },
  };

  String _t(String lang, String key) =>
      _texts[lang]?[key] ?? _texts['fr']![key] ?? key;

  void _buildRecommendations() {
    final List<String> recs = [];

    // Exemples simples de règles. Ici on n’appelle pas encore d’API ni de modèle IA.
    final language = context.read<ThemeProvider>().language;
    final lang = _texts.keys.contains(language) ? language : 'fr';

    if (_selectedCrop == 'wheat') {
      if (_selectedStage == 'vegetative') {
        recs.addAll([
          lang == 'fr'
              ? 'Surveillez les mauvaises herbes précocement et utilisez un désherbage ciblé.'
              : 'راقب الأعشاب الضارة مبكراً واستخدم مكافحة انتقائية.',
          lang == 'fr'
              ? 'Assurez une fertilisation azotée fractionnée pour soutenir la croissance.'
              : 'قسّم التسميد الآزوتي على دفعات لدعم النمو.',
        ]);
      } else if (_selectedStage == 'flowering') {
        recs.add(
          lang == 'fr'
              ? 'Réduisez le stress hydrique pendant la floraison.'
              : 'خفّض الضغط المائي على المحصول خلال فترة الإزهار.',
        );
      }
    } else if (_selectedCrop == 'olive') {
      recs.add(
        lang == 'fr'
            ? 'Taillez les arbres pour améliorer l’aération et réduire les risques de maladie.'
            : 'قُم بتقليم الأشجار لتحسين التهوية وتقليل خطر الأمراض.',
      );
    } else if (_selectedCrop == 'tomato') {
      recs.add(
        lang == 'fr'
            ? 'Surveillez l’humidité des feuilles pour limiter le mildiou.'
            : 'راقب رطوبة الأوراق للحد من اللفحة المتأخرة (الميلديو).',
      );
    } else if (_selectedCrop == 'citrus') {
      recs.add(
        lang == 'fr'
            ? 'Surveillez la présence de taches sur les fruits et les feuilles (tavelure, alternariose).'
            : 'راقب ظهور البقع على الثمار والأوراق (لفحة، تبقع).',
      );
    } else if (_selectedCrop == 'potato') {
      recs.add(
        lang == 'fr'
            ? 'Protégez contre le mildiou de la pomme de terre en évitant l’humidité prolongée sur le feuillage.'
            : 'احمِ البطاطا من اللفحة المتأخرة بتقليل رطوبة الأوراق لفترات طويلة.',
      );
    } else if (_selectedCrop == 'vine') {
      recs.add(
        lang == 'fr'
            ? 'Surveillez l’oïdium et le mildiou de la vigne, surtout en période humide.'
            : 'راقب البياض الدقيقي واللفحة على الكروم خاصة في الفترات الرطبة.',
      );
    }

    if (_selectedGoal == 'sustainability') {
      recs.add(
        lang == 'fr'
            ? 'Privilégiez les produits homologués à faible impact environnemental.'
            : 'استعمل مدخلات زراعية ذات تأثير بيئي منخفض قدر الإمكان.',
      );
    } else if (_selectedGoal == 'quality') {
      recs.add(
        lang == 'fr'
            ? 'Ajustez la fertilisation pour privilégier la qualité plutôt que seulement le volume.'
            : 'عدّل التسميد ليدعم الجودة وليس الكمية فقط.',
      );
    }

    setState(() {
      _recommendations = recs;
    });
  }

  @override
  Widget build(BuildContext context) {
    final language = context.watch<ThemeProvider>().language;
    final lang = _texts.keys.contains(language) ? language : 'fr';
    final isArabic = lang == 'ar';
    final textDirection = isArabic ? TextDirection.rtl : TextDirection.ltr;

    return Directionality(
      textDirection: textDirection,
      child: Scaffold(
        appBar: AppBar(
          title: Text(_t(lang, 'title')),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // La langue vient maintenant des paramètres globaux (ThemeProvider)
              const SizedBox(height: 16),
              Text(
                _t(lang, 'subtitle'),
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 24),
              _buildDropdownCard(
                label: _t(lang, 'crop'),
                value: _selectedCrop,
                items: [
                  DropdownMenuItem(
                    value: 'wheat',
                    child: Text(_t(lang, 'crop_wheat')),
                  ),
                  DropdownMenuItem(
                    value: 'olive',
                    child: Text(_t(lang, 'crop_olive')),
                  ),
                  DropdownMenuItem(
                    value: 'tomato',
                    child: Text(_t(lang, 'crop_tomato')),
                  ),
                  DropdownMenuItem(
                    value: 'citrus',
                    child: Text(_t(lang, 'crop_citrus')),
                  ),
                  DropdownMenuItem(
                    value: 'potato',
                    child: Text(_t(lang, 'crop_potato')),
                  ),
                  DropdownMenuItem(
                    value: 'vine',
                    child: Text(_t(lang, 'crop_vine')),
                  ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _selectedCrop = v);
                },
              ),
              const SizedBox(height: 12),
              _buildDropdownCard(
                label: _t(lang, 'stage'),
                value: _selectedStage,
                items: [
                  DropdownMenuItem(
                    value: 'vegetative',
                    child: Text(_t(lang, 'stage_vegetative')),
                  ),
                  DropdownMenuItem(
                    value: 'flowering',
                    child: Text(_t(lang, 'stage_flowering')),
                  ),
                  DropdownMenuItem(
                    value: 'fruiting',
                    child: Text(_t(lang, 'stage_fruiting')),
                  ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _selectedStage = v);
                },
              ),
              const SizedBox(height: 12),
              _buildDropdownCard(
                label: _t(lang, 'goal'),
                value: _selectedGoal,
                items: [
                  DropdownMenuItem(
                    value: 'yield',
                    child: Text(_t(lang, 'goal_yield')),
                  ),
                  DropdownMenuItem(
                    value: 'quality',
                    child: Text(_t(lang, 'goal_quality')),
                  ),
                  DropdownMenuItem(
                    value: 'sustainability',
                    child: Text(_t(lang, 'goal_sustainability')),
                  ),
                ],
                onChanged: (v) {
                  if (v == null) return;
                  setState(() => _selectedGoal = v);
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _buildRecommendations,
                icon: const Icon(Icons.recommend),
                label: Text(_t(lang, 'generate')),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
              ),
              const SizedBox(height: 24),
              _buildRecommendationList(),
            ],
          ),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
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
      final language = context.watch<ThemeProvider>().language;
      final lang = _texts.keys.contains(language) ? language : 'fr';
      return Text(
        _t(lang, 'noData'),
        style: const TextStyle(color: Colors.grey),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: _recommendations
          .map(
            (rec) => Card(
              elevation: 1,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  rec,
                  style: const TextStyle(height: 1.4),
                ),
              ),
            ),
          )
          .toList(),
    );
  }
}

