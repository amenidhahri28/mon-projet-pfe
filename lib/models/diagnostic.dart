class Diagnostic {
  final int? id;
  final String diseaseName;
  final String type; // 'maladie', 'carence', 'stress'
  final String severity; // 'faible', 'moyenne', 'élevée'
  final String imagePath;
  final DateTime date;
  final String? treatment;
  final String? recommendations;
  final String? prevention;
  final String? top3Json;
  final double? confidence;

  Diagnostic({
    this.id,
    required this.diseaseName,
    required this.type,
    required this.severity,
    required this.imagePath,
    required this.date,
    this.treatment,
    this.recommendations,
    this.prevention,
    this.top3Json,
    this.confidence,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'diseaseName': diseaseName,
      'type': type,
      'severity': severity,
      'imagePath': imagePath,
      'date': date.toIso8601String(),
      'treatment': treatment,
      'recommendations': recommendations,
      'prevention': prevention,
      'top3Json': top3Json,
      'confidence': confidence,
    };
  }

  factory Diagnostic.fromMap(Map<String, dynamic> map) {
    return Diagnostic(
      id: map['id'] as int?,
      diseaseName: map['diseaseName'] as String,
      type: map['type'] as String,
      severity: map['severity'] as String,
      imagePath: map['imagePath'] as String,
      date: DateTime.parse(map['date'] as String),
      treatment: map['treatment'] as String?,
      recommendations: map['recommendations'] as String?,
      prevention: map['prevention'] as String?,
      top3Json: map['top3Json'] as String?,
      confidence: map['confidence'] != null ? (map['confidence'] as num).toDouble() : null,
    );
  }
}

