class Message {
  final String id;
  final String subject;
  final String message;
  final String fromUserId;
  final String fromUserName;
  final String fromUserEmail;
  final bool receivedByAdmin;
  final DateTime createdAt;

  Message({
    required this.id,
    required this.subject,
    required this.message,
    required this.fromUserId,
    required this.fromUserName,
    required this.fromUserEmail,
    required this.receivedByAdmin,
    required this.createdAt,
  });

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['_id'],
      subject: json['subject'],
      message: json['message'],
      fromUserId: json['fromUserId'],
      fromUserName: json['fromUserName'],
      fromUserEmail: json['fromUserEmail'],
      receivedByAdmin: json['receivedByAdmin'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}