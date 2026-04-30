import 'dart:io';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../models/plant_disease.dart';

class ImageAnalysisService {
  // 🔥 Change cette IP par celle de ton PC (celle du serveur Python)
  // Pour connaître ton IP, tape "ipconfig" dans PowerShell
  static const String baseUrl = 'http://192.168.100.31:5000';
  
  Future<PlantDisease> analyzeImage(String imagePath) async {
    final file = File(imagePath);
    
    try {
      // 1. Envoyer l'image au serveur Python
      var request = http.MultipartRequest(
        'POST',
        Uri.parse('$baseUrl/predict'),
      );
      
      request.files.add(
        await http.MultipartFile.fromPath('image', file.path)
      );
      
      // 2. Attendre la réponse
      var response = await request.send();
      var responseBody = await response.stream.bytesToString();
      var data = jsonDecode(responseBody);
      
      // 3. Vérifier la réponse
      if (data['success']) {
        String diseaseName = data['disease'];
        double confidence = data['confidence_percent'] / 100.0;
        
        // Déterminer le type (maladie ou sain)
        bool isHealthy = diseaseName.toLowerCase().contains('healthy');
        String type = isHealthy ? "sain" : "maladie";
        
        // Déterminer la sévérité
        String severity = _severity(confidence);
        
        return PlantDisease(
          name: diseaseName,
          type: type,
          severity: severity,
          treatment: _getTreatment(diseaseName),
          recommendations: _getRecommendations(diseaseName),
          prevention: _getPrevention(diseaseName),
          confidence: confidence,
          top3: [],
        );
      } else {
        throw Exception(data['error'] ?? 'Erreur inconnue');
      }
      
    } catch (e) {
      print("Erreur API: $e");
      // Retourner une maladie par défaut en cas d'erreur
      return PlantDisease(
        name: "Erreur de connexion",
        type: "erreur",
        severity: "inconnu",
        treatment: "Vérifiez que le serveur Python est lancé",
        recommendations: "python server.py",
        prevention: "Assurez-vous que le PC et téléphone sont sur le même WiFi",
        confidence: 0.0,
        top3: [],
      );
    }
  }
  
  String _severity(double conf) {
    if (conf > 0.8) return "grave";
    if (conf > 0.5) return "moyen";
    return "faible";
  }
  
  String _getTreatment(String disease) {
    if (disease.contains('scab')) return "Appliquer un fongicide cuivrique";
    if (disease.contains('rot')) return "Retirer les parties infectées";
    if (disease.contains('rust')) return "Fongicide spécifique rouille";
    if (disease.contains('mildew')) return "Aérer et réduire l'humidité";
    if (disease.contains('blight')) return "Traitement fongicide immédiat";
    if (disease.contains('spot')) return "Supprimer les feuilles atteintes";
    if (disease.contains('healthy')) return "Aucun traitement nécessaire";
    return "Consulter un expert agricole";
  }
  
  String _getRecommendations(String disease) {
    if (disease.contains('healthy')) return "Continuer l'entretien normal";
    return "Traiter immédiatement et surveiller l'évolution";
  }
  
  String _getPrevention(String disease) {
    if (disease.contains('healthy')) return "Maintenir les bonnes pratiques";
    return "Rotation des cultures et surveillance régulière";
  }
  
  Future<bool> checkServerHealth() async {
    try {
      var response = await http.get(Uri.parse('$baseUrl/health'));
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }
}