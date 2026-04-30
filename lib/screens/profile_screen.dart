import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/app_theme.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';
import 'login_page.dart';

class ProfileScreen extends StatefulWidget {
  final bool isFirstTime;

  const ProfileScreen({super.key, this.isFirstTime = false});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _regionController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  String _selectedGender = 'Homme';
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  bool _isDarkMode = false;
  String? _profileImagePath;
  
  final ImagePicker _picker = ImagePicker();
  final AuthService _authService = AuthService();

  final List<String> _genders = ['Homme', 'Femme', 'Autre'];

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadTheme();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    _nameController.text = prefs.getString('user_name') ?? '';
    _regionController.text = prefs.getString('user_region') ?? '';
    _phoneController.text = prefs.getString('user_phone') ?? '';
    _emailController.text = prefs.getString('user_email') ?? '';
    _selectedGender = prefs.getString('user_gender') ?? 'Homme';
    _profileImagePath = prefs.getString('profile_image');
    final birthStr = prefs.getString('birth_date');
    if (birthStr != null) {
      _selectedDate = DateTime.parse(birthStr);
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDarkMode = prefs.getBool('is_dark_mode') ?? false;
    if (mounted) setState(() {});
  }

  Future<void> _saveTheme() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', _isDarkMode);
  }

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      _profileImagePath = image.path;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image', image.path);
      if (mounted) {
        _showSnackBar('Photo mise à jour', Colors.green);
        setState(() {});
      }
    }
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      _selectedDate = picked;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('birth_date', picked.toIso8601String());
      if (mounted) {
        _showSnackBar('Date mise à jour', Colors.green);
        setState(() {});
      }
    }
  }

  Future<void> _saveProfile() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      await Future.delayed(const Duration(seconds: 1));
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', _nameController.text.trim());
      await prefs.setString('user_region', _regionController.text.trim());
      await prefs.setString('user_phone', _phoneController.text.trim());
      await prefs.setString('user_email', _emailController.text.trim());
      await prefs.setString('user_gender', _selectedGender);
      await prefs.setString('user_password', _passwordController.text.trim());
      
      if (mounted) {
        _showSnackBar('Profil enregistré !', Colors.green);
        setState(() => _isLoading = false);
      }
      
      if (widget.isFirstTime && mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    }
  }

  Future<void> _deleteAccount() async {
    final TextEditingController emailCtrl = TextEditingController();
    final TextEditingController passwordCtrl = TextEditingController();
    
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        return AlertDialog(
          title: const Text('Supprimer le compte'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Cette action est irréversible.'),
              const SizedBox(height: 16),
              TextField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: passwordCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Mot de passe',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Annuler'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Supprimer', style: TextStyle(color: Colors.red)),
            ),
          ],
        );
      },
    );
    
    if (confirmed == true) {
      final prefs = await SharedPreferences.getInstance();
      final savedEmail = prefs.getString('user_email') ?? '';
      final savedPassword = prefs.getString('user_password') ?? '';
      
      if (emailCtrl.text.trim() == savedEmail && 
          passwordCtrl.text.trim() == savedPassword) {
        if (mounted) setState(() => _isLoading = true);
        
        try {
          final result = await _authService.deleteAccount();
          
          if (result['success'] == true) {
            await prefs.clear();
            // Ne pas afficher de snackbar avant la navigation
            if (mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const LoginPage()),
                (route) => false,
              );
            }
          } else {
            if (mounted) {
              _showSnackBar(result['error'] ?? 'Erreur lors de la suppression', Colors.red);
              setState(() => _isLoading = false);
            }
          }
        } catch (e) {
          if (mounted) {
            _showSnackBar('Erreur: $e', Colors.red);
            setState(() => _isLoading = false);
          }
        }
      } else {
        if (mounted) {
          _showSnackBar('Email ou mot de passe incorrect', Colors.red);
        }
      }
    }
    
    emailCtrl.dispose();
    passwordCtrl.dispose();
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: color),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _regionController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: _isDarkMode ? ThemeData.dark() : ThemeData.light(),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Profil Utilisateur'),
          automaticallyImplyLeading: !widget.isFirstTime,
          actions: [
            IconButton(
              icon: Icon(_isDarkMode ? Icons.light_mode : Icons.dark_mode),
              onPressed: () {
                setState(() {
                  _isDarkMode = !_isDarkMode;
                  _saveTheme();
                });
              },
            ),
          ],
        ),
        body: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      if (widget.isFirstTime) ...[
                        const Icon(Icons.person_add, size: 80, color: AppTheme.primaryColor),
                        const SizedBox(height: 16),
                        const Text('Bienvenue dans AgriSmart', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold), textAlign: TextAlign.center),
                        const SizedBox(height: 32),
                      ],
                      Center(
                        child: Column(
                          children: [
                            GestureDetector(
                              onTap: _pickImage,
                              child: CircleAvatar(
                                radius: 50,
                                backgroundColor: AppTheme.primaryColor,
                                backgroundImage: _profileImagePath != null ? FileImage(File(_profileImagePath!)) : null,
                                child: _profileImagePath == null ? const Icon(Icons.person, size: 50, color: Colors.white) : null,
                              ),
                            ),
                            const SizedBox(height: 8),
                            TextButton(onPressed: _pickImage, child: const Text('Changer la photo')),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(labelText: 'Nom complet', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
                        validator: (value) => value == null || value.trim().isEmpty ? 'Veuillez entrer votre nom' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(labelText: 'Téléphone', prefixIcon: Icon(Icons.phone), border: OutlineInputBorder()),
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _regionController,
                        decoration: const InputDecoration(labelText: 'Région', prefixIcon: Icon(Icons.location_on), border: OutlineInputBorder()),
                        validator: (value) => value == null || value.trim().isEmpty ? 'Veuillez entrer votre région' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email), border: OutlineInputBorder()),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) => value == null || value.trim().isEmpty ? 'Veuillez entrer votre email' : null,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: true,
                        decoration: const InputDecoration(labelText: 'Mot de passe', prefixIcon: Icon(Icons.lock), border: OutlineInputBorder()),
                        validator: (value) => value == null || value.trim().isEmpty ? 'Veuillez entrer votre mot de passe' : null,
                      ),
                      const SizedBox(height: 16),
                      GestureDetector(
                        onTap: _selectDate,
                        child: AbsorbPointer(
                          child: TextFormField(
                            decoration: const InputDecoration(labelText: 'Date de naissance', prefixIcon: Icon(Icons.cake), border: OutlineInputBorder()),
                            controller: TextEditingController(text: '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}'),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _selectedGender,
                        decoration: const InputDecoration(labelText: 'Genre', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
                        items: _genders.map((gender) => DropdownMenuItem<String>(value: gender, child: Text(gender))).toList(),
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedGender = value);
                          }
                        },
                      ),
                      const SizedBox(height: 32),
                      ElevatedButton(
                        onPressed: _saveProfile,
                        style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), backgroundColor: AppTheme.primaryColor),
                        child: const Text('Enregistrer', style: TextStyle(fontSize: 16, color: Colors.white)),
                      ),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                        onPressed: _deleteAccount,
                        icon: const Icon(Icons.delete, color: Colors.red),
                        label: const Text('Supprimer mon compte', style: TextStyle(color: Colors.red)),
                        style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.red)),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }
}