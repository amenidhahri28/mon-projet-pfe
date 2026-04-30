import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

import '../models/plant_disease.dart';
import '../models/diagnostic.dart';
import '../services/database_service.dart';
import '../services/auth_service.dart'; // ← pour le token
import 'result_screen.dart';

class AnalysisLoadingScreen extends StatefulWidget {
  final String imagePath;
  final String modelType; // toujours 'leaves'

  const AnalysisLoadingScreen({
    super.key,
    required this.imagePath,
    required this.modelType,
  });

  @override
  State<AnalysisLoadingScreen> createState() => _AnalysisLoadingScreenState();
}

class _AnalysisLoadingScreenState extends State<AnalysisLoadingScreen> {
  String stepText = "Initialisation...";

  @override
  void initState() {
    super.initState();
    _startAnalysis();
  }

  Future<Map<String, dynamic>> _callAPI() async {
    final file = File(widget.imagePath);
    final String url = 'http://192.168.100.31:5000/predict';
    
    print("📡 Appel API: $url");
    
    var request = http.MultipartRequest('POST', Uri.parse(url));
    request.files.add(await http.MultipartFile.fromPath('image', file.path));
    
    var response = await request.send();
    var responseData = await response.stream.bytesToString();
    var data = jsonDecode(responseData);
    
    return data;
  }

  Future<void> _startAnalysis() async {
    try {
      print("=================================");
      print("🚀 ANALYSIS STARTED");
      print("📁 IMAGE: ${widget.imagePath}");
      print("📱 MODEL TYPE: ${widget.modelType}");

      setState(() {
        stepText = "Chargement image...";
      });

      final file = File(widget.imagePath);
      if (!file.existsSync()) {
        throw Exception("Image introuvable");
      }

      await Future.delayed(const Duration(milliseconds: 300));

      setState(() {
        stepText = "Analyse IA en cours...";
      });

      print("🔬 STEP 1: MODEL INFERENCE (${widget.modelType})");
      
      final result = await _callAPI();

      print("✅ RESULT: ${result['disease']}");
      print("📊 CONFIDENCE: ${result['confidence']}");

      // Vérification fond sans feuille
      if (result['disease'] == 'Background without leaves') {
        if (mounted) {
          showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: const Text('Photo non valide'),
              content: const Text('Veuillez prendre une photo claire d\'une feuille de plante.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(_);
                    Navigator.pop(context);
                  },
                  child: const Text('OK'),
                ),
              ],
            ),
          );
        }
        return;
      }

      bool isHealthy = result['disease'].toLowerCase().contains('healthy');
      String type = isHealthy ? "sain" : "maladie";
      String severity = _getSeverity(result['confidence']);
      
      final plantDisease = PlantDisease(
        name: result['disease'],
        type: type,
        severity: severity,
        treatment: _getTreatment(result['disease']),
        recommendations: _getRecommendations(result['disease']),
        prevention: _getPrevention(result['disease']),
        confidence: result['confidence'],
        top3: [],
      );

      final diagnostic = Diagnostic(
        diseaseName: result['disease'],
        type: type,
        severity: severity,
        imagePath: widget.imagePath,
        date: DateTime.now(),
        treatment: _getTreatment(result['disease']),
        recommendations: _getRecommendations(result['disease']),
        prevention: _getPrevention(result['disease']),
        confidence: result['confidence'],
        top3Json: null,
      );

      // 1. Enregistrement local (SQLite)
      final dbService = DatabaseService.instance;
      await dbService.insertDiagnostic(diagnostic);
      print("✅ Diagnostic enregistré dans l'historique local (SQLite)");

      // 2. Envoi centralisé vers MongoDB (via backend Node.js)
      final token = await AuthService.getToken();
      if (token != null) {
        try {
          final response = await http.post(
            Uri.parse('http://192.168.100.31:5001/api/diagnostics'),
            headers: {
              'Content-Type': 'application/json',
              'Authorization': 'Bearer $token',
            },
            body: jsonEncode({
              'diseaseName': diagnostic.diseaseName,
              'type': diagnostic.type,
              'severity': diagnostic.severity,
              'confidence': diagnostic.confidence,
              'imagePath': diagnostic.imagePath,
              'treatment': diagnostic.treatment,
              'recommendations': diagnostic.recommendations,
              'prevention': diagnostic.prevention,
            }),
          );
          if (response.statusCode == 200) {
            print("✅ Diagnostic centralisé dans MongoDB");
          } else {
            print("⚠️ Erreur centralisation: ${response.statusCode}");
          }
        } catch (e) {
          print("⚠️ Échec de l'envoi centralisé: $e");
        }
      } else {
        print("⚠️ Pas de token, diagnostic non centralisé");
      }

      setState(() {
        stepText = "Finalisation du diagnostic...";
      });

      await Future.delayed(const Duration(milliseconds: 500));

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(disease: plantDisease),
        ),
      );

    } catch (e) {
      print("❌ ERROR ANALYSIS: $e");
      if (!mounted) return;
      setState(() {
        stepText = "Erreur d'analyse";
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Erreur: $e")),
      );
    }
  }

  // Fonctions _getSeverity, _getTreatment, etc. inchangées (voir code d'origine)
  String _getSeverity(double confidence) {
    if (confidence > 0.8) return "grave";
    if (confidence > 0.5) return "moyen";
    return "faible";
  }

  String _getTreatment(String disease) {
    if (disease.toLowerCase().contains('scab')) return "Appliquer un fongicide cuivrique";
    if (disease.toLowerCase().contains('rot')) return "Retirer les parties infectées";
    if (disease.toLowerCase().contains('rust')) return "Fongicide spécifique rouille";
    if (disease.toLowerCase().contains('mildew')) return "Aérer et réduire l'humidité";
    if (disease.toLowerCase().contains('blight')) return "Traitement fongicide immédiat";
    if (disease.toLowerCase().contains('spot')) return "Supprimer les feuilles atteintes";
    if (disease.toLowerCase().contains('healthy')) return "Aucun traitement nécessaire";
    return "Consulter un expert agricole";
  }

  String _getRecommendations(String disease) {
    if (disease.toLowerCase().contains('healthy')) return "Continuer l'entretien normal";
    return "Traiter immédiatement et surveiller l'évolution";
  }

  String _getPrevention(String disease) {
    if (disease.toLowerCase().contains('healthy')) return "Maintenir les bonnes pratiques";
    return "Rotation des cultures et surveillance régulière";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.grass, size: 90, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              "Analyse de la feuille",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.file(
                File(widget.imagePath),
                height: 200,
                width: 200,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              stepText,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}