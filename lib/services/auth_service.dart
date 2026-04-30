import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl = 'http://192.168.100.31:5001/api/auth';
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';

  // ============================================================
  // LOGIN
  // ============================================================
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await _saveUserData(data['token'], data['user']);
        return {'success': true, 'user': data['user']};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Email ou mot de passe incorrect'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur de connexion au serveur'};
    }
  }

  // ============================================================
  // REGISTER
  // ============================================================
  Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    String? region,
    String? cropType,
    String? phone,
    String? gender,
    String? birthDate,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password': password,
              'nom': name,
              'region': region ?? '',
              'cropType': cropType ?? 'Tomate',
              'phone': phone ?? '',
              'gender': gender ?? 'Homme',
              'birthDate': birthDate ?? '',
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await _saveUserData(data['token'], data['user']);
        return {'success': true, 'user': data['user']};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Erreur lors de l\'inscription'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur de connexion au serveur'};
    }
  }

  // ============================================================
  // MOT DE PASSE OUBLIÉ
  // ============================================================
  Future<Map<String, dynamic>> sendPasswordResetCode(String email) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/forgot-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email}),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': 'Code envoyé'};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Email non trouvé'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur de connexion au serveur'};
    }
  }

  Future<Map<String, dynamic>> resetPassword(String email, String code, String newPassword) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/reset-password'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'code': code,
              'newPassword': newPassword,
            }),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        return {'success': true, 'message': 'Mot de passe réinitialisé'};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Code invalide'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur de connexion au serveur'};
    }
  }

  // ============================================================
  // SUPPRESSION DU COMPTE
  // ============================================================
  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'error': 'Non connecté'};
      }

      final response = await http
          .delete(
            Uri.parse('$baseUrl/account'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await logout();
        return {'success': true};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Erreur lors de la suppression'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur de connexion au serveur'};
    }
  }

  // ============================================================
  // MISE À JOUR DU PROFIL
  // ============================================================
  Future<Map<String, dynamic>> updateProfile({
    required String name,
    String? region,
    String? cropType,
    String? phone,
    String? gender,
    String? birthDate,
    String? currentPassword,
    String? newPassword,
  }) async {
    try {
      final token = await getToken();
      if (token == null) {
        return {'success': false, 'error': 'Non connecté'};
      }

      final body = <String, dynamic>{'nom': name};
      if (region != null) body['region'] = region;
      if (cropType != null) body['cropType'] = cropType;
      if (phone != null) body['phone'] = phone;
      if (gender != null) body['gender'] = gender;
      if (birthDate != null) body['birthDate'] = birthDate;
      if (currentPassword != null) body['currentPassword'] = currentPassword;
      if (newPassword != null) body['newPassword'] = newPassword;

      final response = await http
          .put(
            Uri.parse('$baseUrl/profile'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode(body),
          )
          .timeout(const Duration(seconds: 10));

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        final currentUserStr = prefs.getString(_userKey);
        if (currentUserStr != null) {
          Map<String, dynamic> currentUser = jsonDecode(currentUserStr);
          currentUser['nom'] = name;
          await prefs.setString(_userKey, jsonEncode(currentUser));
        }
        return {'success': true};
      } else {
        return {
          'success': false,
          'error': data['error'] ?? 'Erreur lors de la mise à jour'
        };
      }
    } catch (e) {
      return {'success': false, 'error': 'Erreur de connexion au serveur'};
    }
  }

  // ============================================================
  // SAUVEGARDE LOCALE
  // ============================================================
  Future<void> _saveUserData(String token, Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user));
    await prefs.setBool('isLoggedIn', true);
    await prefs.setString('userEmail', user['email'] as String);
    await prefs.setString('userName', user['nom'] as String);
  }

  // ============================================================
  // DÉCONNEXION
  // ============================================================
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');
    await prefs.remove('userName');
  }

  // ============================================================
  // RÉCUPÉRER LE TOKEN
  // ============================================================
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  // ============================================================
  // RÉCUPÉRER L'UTILISATEUR
  // ============================================================
  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(_userKey);
    if (userStr != null) {
      return jsonDecode(userStr);
    }
    return null;
  }

  // ============================================================
  // VÉRIFIER SI CONNECTÉ
  // ============================================================
  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }
}