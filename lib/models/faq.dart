class FAQ {
  final int? id;
  final String question;
  final String answer;
  final String category;
  final DateTime createdAt;

  FAQ({
    this.id,
    required this.question,
    required this.answer,
    required this.category,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'question': question,
      'answer': answer,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory FAQ.fromMap(Map<String, dynamic> map) {
    return FAQ(
      id: map['id'] as int?,
      question: map['question'] as String,
      answer: map['answer'] as String,
      category: map['category'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }
}





