import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class NotificationApiService {
  static const String baseUrl = 'http://192.168.100.31:5001/api';

  static Future<Map<String, String>?> _getHeaders() async {
    final token = await AuthService.getToken();
    if (token == null) return null;
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ==================== ADMIN : NOTIFICATIONS ====================
  static Future<Map<String, dynamic>> sendToUsers({
    required String title,
    required String message,
    String type = 'info',
    String? targetUserId, // null = tous
  }) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'error': 'Non connecté'};
      final response = await http.post(
        Uri.parse('$baseUrl/notifications'),
        headers: headers,
        body: jsonEncode({'title': title, 'message': message, 'type': type, 'targetUserId': targetUserId}),
      ).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Notification envoyée'};
      }
      return {'success': false, 'error': data['error'] ?? 'Erreur'};
    } catch (e) {
      return {'success': false, 'error': 'Erreur: $e'};
    }
  }

  // ==================== UTILISATEUR : NOTIFICATIONS ====================
  static Future<Map<String, dynamic>> getNotificationsForMe() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'error': 'Non connecté', 'notifications': []};
      final response = await http.get(Uri.parse('$baseUrl/notifications/me'), headers: headers).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        return {
          'success': true,
          'notifications': List<Map<String, dynamic>>.from(data['notifications'] ?? []),
        };
      }
      return {'success': false, 'error': data['error'] ?? 'Erreur', 'notifications': []};
    } catch (e) {
      return {'success': true, 'notifications': []};
    }
  }

  static Future<bool> markAsRead(String id) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return false;
      final response = await http.put(Uri.parse('$baseUrl/notifications/$id/read'), headers: headers).timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // ==================== UTILISATEUR → ADMIN : MESSAGES ====================
  static Future<Map<String, dynamic>> sendToAdmin({
    required String subject,
    required String message,
  }) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'error': 'Non connecté'};
      final response = await http.post(
        Uri.parse('$baseUrl/messages'),
        headers: headers,
        body: jsonEncode({'subject': subject, 'message': message}),
      ).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Message envoyé à l\'administrateur'};
      }
      return {'success': false, 'error': data['error'] ?? 'Erreur'};
    } catch (e) {
      return {'success': false, 'error': 'Erreur: $e'};
    }
  }

  // ==================== ADMIN : CONSULTATION MESSAGES ====================
  static Future<Map<String, dynamic>> getMessagesFromUsers() async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'error': 'Non connecté', 'messages': []};
      final response = await http.get(Uri.parse('$baseUrl/messages'), headers: headers).timeout(const Duration(seconds: 15));
      final data = jsonDecode(response.body);
      if (response.statusCode == 200 && data['success'] == true) {
        return {
          'success': true,
          'messages': List<Map<String, dynamic>>.from(data['messages'] ?? []),
        };
      }
      return {'success': false, 'error': data['error'] ?? 'Erreur', 'messages': []};
    } catch (e) {
      return {'success': false, 'error': e.toString(), 'messages': []};
    }
  }

  static Future<bool> markAsReceivedByAdmin(String id) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return false;
      final response = await http.put(Uri.parse('$baseUrl/messages/$id/read'), headers: headers).timeout(const Duration(seconds: 10));
      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> deleteMessage(String id) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'error': 'Non connecté'};
      final response = await http.delete(Uri.parse('$baseUrl/messages/$id'), headers: headers).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }

  // ==================== NOTIFICATIONS (suppression) ====================
  static Future<Map<String, dynamic>> deleteNotification(String id) async {
    try {
      final headers = await _getHeaders();
      if (headers == null) return {'success': false, 'error': 'Non connecté'};
      final response = await http.delete(Uri.parse('$baseUrl/notifications/$id'), headers: headers).timeout(const Duration(seconds: 10));
      final data = jsonDecode(response.body);
      return data;
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
}