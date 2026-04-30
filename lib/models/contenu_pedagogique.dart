class ContenuPedagogique {
  final int? id;
  final String title;
  final String content;
  final String type; // 'guide', 'article', 'video'
  final String? videoUrl;
  final String? imageUrl;
  final String category;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime? updatedAt;

  ContenuPedagogique({
    this.id,
    required this.title,
    required this.content,
    required this.type,
    this.videoUrl,
    this.imageUrl,
    required this.category,
    this.isPublished = true,
    required this.createdAt,
    this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'content': content,
      'type': type,
      'videoUrl': videoUrl,
      'imageUrl': imageUrl,
      'category': category,
      'isPublished': isPublished ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  factory ContenuPedagogique.fromMap(Map<String, dynamic> map) {
    return ContenuPedagogique(
      id: map['id'] as int?,
      title: map['title'] as String,
      content: map['content'] as String,
      type: map['type'] as String,
      videoUrl: map['videoUrl'] as String?,
      imageUrl: map['imageUrl'] as String?,
      category: map['category'] as String,
      isPublished: (map['isPublished'] as int) == 1,
      createdAt: DateTime.parse(map['createdAt'] as String),
      updatedAt: map['updatedAt'] != null
          ? DateTime.parse(map['updatedAt'] as String)
          : null,
    );
  }
}





