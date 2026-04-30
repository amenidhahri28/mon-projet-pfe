import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'analysis_loading_screen.dart';
import '../utils/app_theme.dart';

class CaptureImageScreen extends StatefulWidget {
  const CaptureImageScreen({super.key});

  @override
  State<CaptureImageScreen> createState() => _CaptureImageScreenState();
}

class _CaptureImageScreenState extends State<CaptureImageScreen> {
  final ImagePicker _picker = ImagePicker();
  XFile? _capturedImage;

  Future<void> _captureImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );
      if (image != null) {
        setState(() {
          _capturedImage = image;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de capture: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _analyzeImage() {
    if (_capturedImage != null) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => AnalysisLoadingScreen(
            imagePath: _capturedImage!.path,
            modelType: 'leaves',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Capture d\'image'),
        backgroundColor: const Color(0xFF1A4D3E),
      ),
      body: Stack(
        children: [
          // Fond
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/images/plant_bg.jpg'),
                fit: BoxFit.cover,
                opacity: 0.25,
              ),
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (_capturedImage == null) ...[
                  // État avant capture
                  const SizedBox(height: 40),
                  Icon(Icons.camera_alt, size: 100, color: AppTheme.primaryColor),
                  const SizedBox(height: 24),
                  const Text(
                    'Capturez une photo de votre plante',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Assurez-vous que la photo soit claire et que la plante soit bien visible',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 40),
                  ElevatedButton.icon(
                    onPressed: _captureImage,
                    icon: const Icon(Icons.camera),
                    label: const Text('Capturer une photo'),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ] else ...[
                  // État après capture : affiche l’image et les boutons
                  Card(
                    elevation: 4,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                          child: Image.file(
                            File(_capturedImage!.path),
                            height: 300,
                            width: double.infinity,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              SizedBox(
                                width: 120,
                                child: OutlinedButton.icon(
                                  onPressed: () => setState(() => _capturedImage = null),
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Reprendre'),
                                ),
                              ),
                              SizedBox(
                                width: 120,
                                child: ElevatedButton.icon(
                                  onPressed: _analyzeImage,
                                  icon: const Icon(Icons.search),
                                  label: const Text('Analyser'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}