import 'package:flutter/material.dart';
import '../models/contenu_pedagogique.dart';
import '../services/content_service.dart';
import '../utils/app_theme.dart';

class EditContentScreen extends StatefulWidget {
  final ContenuPedagogique? contenu;

  const EditContentScreen({super.key, this.contenu});

  @override
  State<EditContentScreen> createState() => _EditContentScreenState();
}

class _EditContentScreenState extends State<EditContentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _videoUrlController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final ContentService _contentService = ContentService.instance;

  String _selectedType = 'article';
  String _selectedCategory = 'Général';
  bool _isPublished = true;
  bool _isSaving = false;

  final List<String> _types = ['article', 'guide', 'video'];
  final List<String> _categories = [
    'Général',
    'Maladies',
    'Carences',
    'Photo',
    'Traitement',
    'Prévention',
  ];

  @override
  void initState() {
    super.initState();
    if (widget.contenu != null) {
      final contenu = widget.contenu!;
      _titleController.text = contenu.title;
      _contentController.text = contenu.content;
      _videoUrlController.text = contenu.videoUrl ?? '';
      _imageUrlController.text = contenu.imageUrl ?? '';
      _selectedType = contenu.type;
      _selectedCategory = contenu.category;
      _isPublished = contenu.isPublished;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _videoUrlController.dispose();
    _imageUrlController.dispose();
    super.dispose();
  }

  Future<void> _saveContent() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final contenu = ContenuPedagogique(
        id: widget.contenu?.id,
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        type: _selectedType,
        videoUrl: _videoUrlController.text.trim().isEmpty
            ? null
            : _videoUrlController.text.trim(),
        imageUrl: _imageUrlController.text.trim().isEmpty
            ? null
            : _imageUrlController.text.trim(),
        category: _selectedCategory,
        isPublished: _isPublished,
        createdAt: widget.contenu?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      if (widget.contenu == null) {
        await _contentService.insertContenu(contenu);
      } else {
        await _contentService.updateContenu(contenu);
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(widget.contenu == null
              ? 'Contenu créé avec succès'
              : 'Contenu mis à jour avec succès'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur : $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contenu == null ? 'Nouveau contenu' : 'Modifier le contenu'),
        actions: [
          IconButton(
            icon: _isSaving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveContent,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'Titre *',
                  hintText: 'Titre du contenu',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer un titre';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedType,
                decoration: const InputDecoration(
                  labelText: 'Type *',
                  border: OutlineInputBorder(),
                ),
                items: _types.map((type) {
                  return DropdownMenuItem(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedType = value!);
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Catégorie *',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value!);
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _contentController,
                maxLines: 10,
                decoration: const InputDecoration(
                  labelText: 'Contenu *',
                  hintText: 'Contenu détaillé...',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Veuillez entrer le contenu';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              if (_selectedType == 'video')
                TextFormField(
                  controller: _videoUrlController,
                  decoration: const InputDecoration(
                    labelText: 'URL de la vidéo',
                    hintText: 'https://...',
                    prefixIcon: Icon(Icons.video_library),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.url,
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _imageUrlController,
                decoration: const InputDecoration(
                  labelText: 'URL de l\'image',
                  hintText: 'https://...',
                  prefixIcon: Icon(Icons.image),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.url,
              ),
              const SizedBox(height: 16),
              SwitchListTile(
                title: const Text('Publié'),
                subtitle: const Text('Le contenu sera visible pour les utilisateurs'),
                value: _isPublished,
                onChanged: (value) {
                  setState(() => _isPublished = value);
                },
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveContent,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primaryColor,
                ),
                child: _isSaving
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Enregistrer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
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





