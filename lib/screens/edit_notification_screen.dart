import 'package:flutter/material.dart';
import '../models/notification_alert.dart';
import '../services/notification_service.dart';
import '../services/notification_api_service.dart';
import '../utils/app_theme.dart';

class EditNotificationScreen extends StatefulWidget {
  final NotificationAlert? notification;

  const EditNotificationScreen({super.key, this.notification});

  @override
  State<EditNotificationScreen> createState() => _EditNotificationScreenState();
}

class _EditNotificationScreenState extends State<EditNotificationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final NotificationService _notificationService = NotificationService.instance;

  String _selectedType = 'info';
  bool _isSaving = false;
  DateTime? _scheduledDate;
  TimeOfDay? _scheduledTime;

  final List<String> _types = ['info', 'saisonnier', 'urgent'];

  @override
  void initState() {
    super.initState();
    if (widget.notification != null) {
      final notification = widget.notification!;
      _titleController.text = notification.title;
      _messageController.text = notification.message;
      _selectedType = notification.type;
      _scheduledDate = notification.scheduledFor;
      if (_scheduledDate != null) {
        _scheduledTime = TimeOfDay.fromDateTime(_scheduledDate!);
      }
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _scheduledDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _scheduledDate = picked);
      _scheduledTime ??= TimeOfDay.now();
    }
  }

  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _scheduledTime ?? TimeOfDay.now(),
    );
    if (picked != null) {
      setState(() => _scheduledTime = picked);
    }
  }

  Future<void> _saveNotification() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      DateTime? scheduledFor;
      if (_scheduledDate != null && _scheduledTime != null) {
        scheduledFor = DateTime(
          _scheduledDate!.year,
          _scheduledDate!.month,
          _scheduledDate!.day,
          _scheduledTime!.hour,
          _scheduledTime!.minute,
        );
      }

      final notification = NotificationAlert(
        id: widget.notification?.id,
        title: _titleController.text.trim(),
        message: _messageController.text.trim(),
        type: _selectedType,
        targetGroup: null, // Pas de ciblage avancé pour l'instant
        createdAt: widget.notification?.createdAt ?? DateTime.now(),
        scheduledFor: scheduledFor,
        isSent: widget.notification?.isSent ?? false,
      );

      // ✅ Envoyer la notification à TOUS les utilisateurs (ciblage simplifié)
      final apiResult = await NotificationApiService.sendToUsers(
        title: notification.title,
        message: notification.message,
        type: notification.type,
        // Pas de targetUserId → notification globale
      );

      if (!mounted) return;

      if (apiResult['success'] == true) {
        // Sauvegarde locale avec isSent = true
        final sentNotification = NotificationAlert(
          id: notification.id,
          title: notification.title,
          message: notification.message,
          type: notification.type,
          targetGroup: null,
          createdAt: notification.createdAt,
          scheduledFor: notification.scheduledFor,
          isSent: true,
        );
        if (widget.notification == null) {
          await _notificationService.insertNotification(sentNotification);
        } else {
          await _notificationService.updateNotification(sentNotification);
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiResult['message'] ?? 'Notification envoyée avec succès à tous les utilisateurs'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(apiResult['error'] ?? 'Erreur d\'envoi'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur : $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.notification == null ? 'Nouvelle notification' : 'Modifier la notification'),
        actions: [
          IconButton(
            icon: _isSaving
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.save),
            onPressed: _isSaving ? null : _saveNotification,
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
                  hintText: 'Titre de la notification',
                  border: OutlineInputBorder(),
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Veuillez entrer un titre' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _messageController,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Message *',
                  hintText: 'Contenu de la notification',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                validator: (value) => (value == null || value.trim().isEmpty) ? 'Veuillez entrer un message' : null,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: const InputDecoration(labelText: 'Type *', border: OutlineInputBorder()),
                items: _types.map((type) {
                  String label;
                  switch (type) {
                    case 'urgent': label = 'Urgent'; break;
                    case 'saisonnier': label = 'Saisonnier'; break;
                    case 'info': label = 'Information'; break;
                    default: label = type;
                  }
                  return DropdownMenuItem(value: type, child: Text(label));
                }).toList(),
                onChanged: (value) => setState(() => _selectedType = value!),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Planification (optionnel)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 16),
                      ListTile(
                        leading: const Icon(Icons.calendar_today),
                        title: Text(_scheduledDate == null
                            ? 'Sélectionner une date'
                            : 'Date: ${_scheduledDate!.day}/${_scheduledDate!.month}/${_scheduledDate!.year}'),
                        trailing: IconButton(icon: const Icon(Icons.edit), onPressed: _selectDate),
                        onTap: _selectDate,
                      ),
                      if (_scheduledDate != null)
                        ListTile(
                          leading: const Icon(Icons.access_time),
                          title: Text(_scheduledTime == null
                              ? 'Sélectionner une heure'
                              : 'Heure: ${_scheduledTime!.format(context)}'),
                          trailing: IconButton(icon: const Icon(Icons.edit), onPressed: _selectTime),
                          onTap: _selectTime,
                        ),
                      if (_scheduledDate != null)
                        TextButton.icon(
                          onPressed: () => setState(() { _scheduledDate = null; _scheduledTime = null; }),
                          icon: const Icon(Icons.clear),
                          label: const Text('Supprimer la planification'),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveNotification,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  backgroundColor: AppTheme.primaryColor,
                ),
                child: _isSaving
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)))
                    : const Text('Envoyer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}