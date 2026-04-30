class Feedback {
  final int? id;
  final String name;
  final String email;
  final String type; // 'suggestion', 'probleme', 'autre'
  final String subject;
  final String message;
  final DateTime createdAt;
  final bool isRead;

  Feedback({
    this.id,
    required this.name,
    required this.email,
    required this.type,
    required this.subject,
    required this.message,
    required this.createdAt,
    this.isRead = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'type': type,
      'subject': subject,
      'message': message,
      'createdAt': createdAt.toIso8601String(),
      'isRead': isRead ? 1 : 0,
    };
  }

  factory Feedback.fromMap(Map<String, dynamic> map) {
    return Feedback(
      id: map['id'] as int?,
      name: map['name'] as String,
      email: map['email'] as String,
      type: map['type'] as String,
      subject: map['subject'] as String,
      message: map['message'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
      isRead: (map['isRead'] as int) == 1,
    );
  }
}





