class NotificationAlert {
  final int? id;
  final String title;
  final String message;
  final String type; // 'saisonnier', 'urgent', 'info'
  final String? targetGroup; // 'tous', 'agriculteurs', 'region_specific'
  final DateTime createdAt;
  final DateTime? scheduledFor;
  final bool isSent;

  NotificationAlert({
    this.id,
    required this.title,
    required this.message,
    required this.type,
    this.targetGroup,
    required this.createdAt,
    this.scheduledFor,
    this.isSent = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'message': message,
      'type': type,
      'targetGroup': targetGroup,
      'createdAt': createdAt.toIso8601String(),
      'scheduledFor': scheduledFor?.toIso8601String(),
      'isSent': isSent ? 1 : 0,
    };
  }

  factory NotificationAlert.fromMap(Map<String, dynamic> map) {
    return NotificationAlert(
      id: map['id'] as int?,
      title: map['title'] as String,
      message: map['message'] as String,
      type: map['type'] as String,
      targetGroup: map['targetGroup'] as String?,
      createdAt: DateTime.parse(map['createdAt'] as String),
      scheduledFor: map['scheduledFor'] != null
          ? DateTime.parse(map['scheduledFor'] as String)
          : null,
      isSent: (map['isSent'] as int) == 1,
    );
  }
}





