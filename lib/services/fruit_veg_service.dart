import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FruitVegService {
  static const String baseUrl = 'http://192.168.100.31:5002';
  
  Future<Map<String, dynamic>> diagnose(File imageFile) async {
    try {
      var request = http.MultipartRequest('POST', Uri.parse('$baseUrl/predict'));
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));
      
      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      
      print('Response status: ${response.statusCode}');
      print('Response body: $responseBody');
      
      if (response.statusCode == 200) {
        var data = jsonDecode(responseBody);
        return {
          'success': true,
          'disease': data['disease'],
          'confidence': data['confidence'],
        };
      } else {
        return {'success': false, 'error': 'Erreur serveur: ${response.statusCode}'};
      }
    } catch (e) {
      return {'success': false, 'error': e.toString()};
    }
  }
  
  Future<bool> checkHealth() async {
    try {
      var response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}