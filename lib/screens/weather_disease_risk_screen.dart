import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class WeatherDiseaseRiskScreen extends StatefulWidget {
  const WeatherDiseaseRiskScreen({super.key});

  @override
  State<WeatherDiseaseRiskScreen> createState() => _WeatherDiseaseRiskScreenState();
}

class _WeatherDiseaseRiskScreenState extends State<WeatherDiseaseRiskScreen> {
  double _temperature = 22.0;
  int _humidity = 70;
  double _rainfall = 0.0;
  double _windSpeed = 10.0;
  String _riskLevel = "Faible";
  Color _riskColor = Colors.green;
  String _advice = "Conditions favorables. Surveillez régulièrement vos cultures.";

  void _calculateRisk() {
    double risk = 0.0;

    // Humidité
    if (_humidity > 80) {
      risk += 0.4;
    } else if (_humidity > 65) risk += 0.2;

    // Température
    if (_temperature > 18 && _temperature < 28) {
      risk += 0.3;
    } else if (_temperature > 28) risk += 0.1;

    // Pluie
    if (_rainfall > 5) {
      risk += 0.2;
    } else if (_rainfall > 2) risk += 0.1;

    // Vent
    if (_windSpeed > 20) risk += 0.1;

    setState(() {
      if (risk > 0.7) {
        _riskLevel = "Élevé";
        _riskColor = Colors.red;
        _advice = "Risque élevé ! Traitez immédiatement vos cultures.";
      } else if (risk > 0.4) {
        _riskLevel = "Moyen";
        _riskColor = Colors.orange;
        _advice = "Risque modéré. Appliquez un traitement préventif si nécessaire.";
      } else {
        _riskLevel = "Faible";
        _riskColor = Colors.green;
        _advice = "Conditions favorables. Surveillez régulièrement vos cultures.";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Risque maladie selon la météo"),
        backgroundColor: AppTheme.primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Température
            _buildSliderCard(
              label: "Température",
              value: _temperature,
              min: 0,
              max: 45,
              unit: "°C",
              onChanged: (v) => setState(() => _temperature = v),
            ),
            const SizedBox(height: 12),
            // Humidité
            _buildSliderCard(
              label: "Humidité",
              value: _humidity.toDouble(),
              min: 0,
              max: 100,
              unit: "%",
              isInt: true,
              onChanged: (v) => setState(() => _humidity = v.round()),
            ),
            const SizedBox(height: 12),
            // Pluie
            _buildSliderCard(
              label: "Pluie",
              value: _rainfall,
              min: 0,
              max: 20,
              unit: "mm",
              onChanged: (v) => setState(() => _rainfall = v),
            ),
            const SizedBox(height: 12),
            // Vent
            _buildSliderCard(
              label: "Vent",
              value: _windSpeed,
              min: 0,
              max: 50,
              unit: "km/h",
              onChanged: (v) => setState(() => _windSpeed = v),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _calculateRisk,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text("Calculer le risque", style: TextStyle(fontSize: 16)),
            ),
            const SizedBox(height: 24),
            // Carte résultat
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              color: _riskColor.withOpacity(0.1),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Icon(Icons.warning_amber, size: 48),
                    const SizedBox(height: 8),
                    const Text("Niveau de risque", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Text(_riskLevel, style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _riskColor)),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      height: 8,
                      decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(4)),
                      child: FractionallySizedBox(
                        widthFactor: _riskLevel == "Élevé" ? 0.9 : (_riskLevel == "Moyen" ? 0.6 : 0.3),
                        child: Container(decoration: BoxDecoration(color: _riskColor, borderRadius: BorderRadius.circular(4))),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(_advice, textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: _riskColor)),
                  ],
                ),
              ),
            ),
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
    required String unit,
    bool isInt = false,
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
                Text(
                  isInt ? "${value.round()}$unit" : "${value.toStringAsFixed(1)}$unit",
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            Slider(
              value: value,
              min: min,
              max: max,
              divisions: isInt ? (max - min).toInt() : 100,
              label: isInt ? "${value.round()}$unit" : "${value.toStringAsFixed(1)}$unit",
              onChanged: onChanged,
              activeColor: AppTheme.primaryColor,
            ),
          ],
        ),
      ),
    );
  }
}