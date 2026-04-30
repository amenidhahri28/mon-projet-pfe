import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/message.dart';
import 'auth_service.dart';

class AdminMessageService {
  static const String baseUrl = 'http://192.168.100.31:5001'; // À adapter

  static Future<List<Message>> fetchAllMessages() async {
    final token = await AuthService.getToken();
    if (token == null) throw Exception('Non authentifié');

    final response = await http.get(
      Uri.parse('$baseUrl/api/messages'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List<dynamic> messagesJson = data['messages'];
      return messagesJson.map((json) => Message.fromJson(json)).toList();
    } else {
      throw Exception('Erreur ${response.statusCode}: ${response.body}');
    }
  }

  static Future<void> markAsRead(String messageId) async {
    final token = await AuthService.getToken();
    if (token == null) throw Exception('Non authentifié');

    await http.put(
      Uri.parse('$baseUrl/api/messages/$messageId/read'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
    );
  }
}