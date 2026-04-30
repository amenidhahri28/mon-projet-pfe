class PlantDisease {
  final String name;
  final String type;          // 'sain' ou 'maladie'
  final String severity;      // gravité (ex: 'faible', 'moyenne', 'élevée')
  final String treatment;
  final String recommendations;
  final String prevention;
  final double confidence;
  final List<Map<String, dynamic>> top3;

  PlantDisease({
    required this.name,
    required this.type,
    required this.severity,
    required this.treatment,
    required this.recommendations,
    required this.prevention,
    required this.confidence,
    required this.top3,
  });
}