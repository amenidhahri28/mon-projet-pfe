import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class AuthService {
  static const String baseUrl = 'http://localhost:5000/api/auth';
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _refreshTokenKey = 'refresh_token';
  
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    scopes: ['email', 'profile'],
  );

  // ========== AUTHENTIFICATION STANDARD ==========
  
  Future<Map<String, dynamic>> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await _saveUserData(data['token'], data['user'], data['refreshToken']);
        return {'success': true, 'user': data['user']};
      }
      return {'success': false, 'error': data['error'] ?? 'Erreur de connexion'};
    } catch (e) {
      return {'success': false, 'error': 'Erreur: $e'};
    }
  }

  Future<Map<String, dynamic>> register({required String email, required String password, required String nom}) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'nom': nom}),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201 && data['success'] == true) {
        await _saveUserData(data['token'], data['user'], data['refreshToken']);
        return {'success': true, 'user': data['user']};
      }
      return {'success': false, 'error': data['error'] ?? 'Erreur inscription'};
    } catch (e) {
      return {'success': false, 'error': 'Erreur: $e'};
    }
  }

  // ========== AUTHENTIFICATION GOOGLE ==========
  
  Future<Map<String, dynamic>> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      
      if (googleUser == null) {
        return {'success': false, 'error': 'Connexion annulée'};
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      
      // Envoyer le token Google à votre backend
      final response = await http.post(
        Uri.parse('$baseUrl/google'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'idToken': googleAuth.idToken,
          'accessToken': googleAuth.accessToken,
          'email': googleUser.email,
          'name': googleUser.displayName,
          'photoUrl': googleUser.photoUrl,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await _saveUserData(data['token'], data['user'], data['refreshToken']);
        return {'success': true, 'user': data['user']};
      }
      
      return {'success': false, 'error': data['error'] ?? 'Erreur Google Sign-In'};
    } catch (e) {
      return {'success': false, 'error': 'Erreur: $e'};
    }
  }

  // ========== AUTHENTIFICATION FACEBOOK ==========
  
  Future<Map<String, dynamic>> signInWithFacebook() async {
    try {
      final LoginResult result = await FacebookAuth.instance.login(
        permissions: ['email', 'public_profile'],
      );

      if (result.status == LoginStatus.success) {
        final AccessToken accessToken = result.accessToken!;
        
        // Récupérer les infos utilisateur
        final userData = await FacebookAuth.instance.getUserData(
          fields: "email,name,picture",
        );

        // Envoyer à votre backend
        final response = await http.post(
          Uri.parse('$baseUrl/facebook'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'accessToken': accessToken.token,
            'userId': accessToken.userId,
            'email': userData['email'],
            'name': userData['name'],
            'photoUrl': userData['picture']['data']['url'],
          }),
        );

        final data = jsonDecode(response.body);

        if (response.statusCode == 200 && data['success'] == true) {
          await _saveUserData(data['token'], data['user'], data['refreshToken']);
          return {'success': true, 'user': data['user']};
        }
        
        return {'success': false, 'error': data['error'] ?? 'Erreur Facebook'};
      }
      
      return {'success': false, 'error': 'Connexion Facebook annulée'};
    } catch (e) {
      return {'success': false, 'error': 'Erreur: $e'};
    }
  }

  // ========== AUTHENTIFICATION APPLE ==========
  
  Future<Map<String, dynamic>> signInWithApple() async {
    try {
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );

      // Envoyer à votre backend
      final response = await http.post(
        Uri.parse('$baseUrl/apple'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'identityToken': credential.identityToken,
          'authorizationCode': credential.authorizationCode,
          'email': credential.email,
          'givenName': credential.givenName,
          'familyName': credential.familyName,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        await _saveUserData(data['token'], data['user'], data['refreshToken']);
        return {'success': true, 'user': data['user']};
      }
      
      return {'success': false, 'error': data['error'] ?? 'Erreur Apple Sign-In'};
    } catch (e) {
      return {'success': false, 'error': 'Erreur: $e'};
    }
  }

  // ========== GESTION DES TOKENS ==========
  
  Future<void> _saveUserData(String token, Map<String, dynamic> user, String? refreshToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    await prefs.setString(_userKey, jsonEncode(user));
    await prefs.setBool('isLoggedIn', true);
    
    if (refreshToken != null) {
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove('isLoggedIn');
    await prefs.remove('userEmail');
    
    // Déconnexion des services sociaux
    await GoogleSignIn().signOut();
    await FacebookAuth.instance.logOut();
    
    // Nettoyer le stockage sécurisé
    const secureStorage = FlutterSecureStorage();
    await secureStorage.delete(key: _refreshTokenKey);
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    if (token == null) return false;
    
    // Vérifier si le token est expiré
    try {
      bool isExpired = JwtDecoder.isExpired(token);
      return !isExpired;
    } catch (e) {
      return false;
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  static Future<Map<String, dynamic>?> getCurrentUser() async {
    final prefs = await SharedPreferences.getInstance();
    final userStr = prefs.getString(_userKey);
    if (userStr != null) {
      return jsonDecode(userStr);
    }
    return null;
  }

  // Rafraîchir le token
  Future<bool> refreshToken() async {
    try {
      final oldToken = await AuthService.getToken();
      final refreshToken = await _secureStorage.read(key: _refreshTokenKey);
      
      if (oldToken == null || refreshToken == null) return false;

      final response = await http.post(
        Uri.parse('$baseUrl/refresh'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'token': oldToken,
          'refreshToken': refreshToken,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_tokenKey, data['token']);
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
