import 'package:flutter/material.dart';
import '../models/feedback.dart' as models;
import '../services/feedback_service.dart';
import '../services/notification_api_service.dart';
import '../services/auth_service.dart';
import '../utils/app_theme.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});

  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  final FeedbackService _feedbackService = FeedbackService.instance;
  
  String _selectedType = 'suggestion';
  bool _isSubmitting = false;

  final List<Map<String, String>> _types = [
    {'value': 'suggestion', 'label': 'Suggestion'},
    {'value': 'probleme', 'label': 'Problème'},
    {'value': 'autre', 'label': 'Autre'},
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  // ✅ Méthode utilitaire pour afficher un snackbar en toute sécurité
  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  Future<void> _submitFeedback() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final feedback = models.Feedback(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        type: _selectedType,
        subject: _subjectController.text.trim(),
        message: _messageController.text.trim(),
        createdAt: DateTime.now(),
      );

      // Sauvegarde locale
      await _feedbackService.insertFeedback(feedback);

      // Récupération de l'utilisateur courant (optionnel)
      final user = await AuthService.getCurrentUser();
      if (mounted) {
        print('👤 Utilisateur connecté : $user');
      }

      // Envoi réel à l'administrateur (backend MongoDB)
      final apiResult = await NotificationApiService.sendToAdmin(
        subject: feedback.subject,
        message: 'Type: ${_getTypeLabel(_selectedType)}\n\n${feedback.message}',
      );
      if (mounted) {
        print('📡 Réponse API : $apiResult');
      }

      if (!mounted) return;

      if (apiResult['success'] == true) {
        _showSnackBar(
          apiResult['message'] ?? 'Votre message a été envoyé avec succès à l\'administrateur.',
          Colors.green,
        );

        // Réinitialiser le formulaire
        _nameController.clear();
        _emailController.clear();
        _subjectController.clear();
        _messageController.clear();
        setState(() => _selectedType = 'suggestion');
      } else {
        _showSnackBar(
          apiResult['error'] ?? 'Erreur lors de l\'envoi au serveur.',
          Colors.red,
        );
      }
    } catch (e) {
      if (mounted) {
        _showSnackBar('Erreur lors de l\'envoi : $e', Colors.red);
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'suggestion': return '💡 Suggestion';
      case 'probleme': return '⚠️ Problème';
      case 'autre': return '📝 Autre';
      default: return type;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Feedback & Assistance'),
        backgroundColor: const Color(0xFF1A4D3E),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.feedback, size: 64, color: AppTheme.primaryColor),
              const SizedBox(height: 16),
              const Text(
                'Votre avis nous intéresse !',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Envoyez-nous vos suggestions, signalez un problème ou partagez vos idées pour améliorer l\'application.',
                style: TextStyle(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nom *',
                  hintText: 'Votre nom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Veuillez entrer votre nom' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email *',
                  hintText: 'votre@email.com',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Veuillez entrer votre email';
                  if (!value.contains('@')) return 'Veuillez entrer un email valide';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type de message *',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _types.map((type) => DropdownMenuItem(value: type['value'], child: Text(type['label']!))).toList(),
                onChanged: (value) => setState(() => _selectedType = value!),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _subjectController,
                decoration: const InputDecoration(
                  labelText: 'Sujet *',
                  hintText: 'Résumé de votre message',
                  prefixIcon: Icon(Icons.subject),
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Veuillez entrer un sujet' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                maxLines: 6,
                decoration: const InputDecoration(
                  labelText: 'Message *',
                  hintText: 'Décrivez votre suggestion, problème ou commentaire...',
                  prefixIcon: Icon(Icons.message),
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return 'Veuillez entrer un message';
                  if (value.trim().length < 10) return 'Le message doit contenir au moins 10 caractères';
                  return null;
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submitFeedback,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primaryColor,
                ),
                child: _isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Envoyer',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
              ),
              const SizedBox(height: 16),
              Card(
                color: Colors.blue[50],
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.blue[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Nous vous répondrons dans les plus brefs délais.',
                          style: TextStyle(color: Colors.blue[900], fontSize: 12),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}