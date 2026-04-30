class Tutoriel {
  final int? id;
  final String title;
  final String description;
  final String videoUrl;
  final String? thumbnailUrl;
  final String category; // 'maladie', 'carence', 'photo', 'general'
  final int duration; // en secondes
  final DateTime createdAt;

  Tutoriel({
    this.id,
    required this.title,
    required this.description,
    required this.videoUrl,
    this.thumbnailUrl,
    required this.category,
    required this.duration,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'videoUrl': videoUrl,
      'thumbnailUrl': thumbnailUrl,
      'category': category,
      'duration': duration,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Tutoriel.fromMap(Map<String, dynamic> map) {
    return Tutoriel(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String,
      videoUrl: map['videoUrl'] as String,
      thumbnailUrl: map['thumbnailUrl'] as String?,
      category: map['category'] as String,
      duration: map['duration'] as int,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}





