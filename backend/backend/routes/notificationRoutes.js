const express = require('express');
const jwt = require('jsonwebtoken');
const mongoose = require('mongoose');

const router = express.Router();

// Récupérer les modèles (définis dans server.js)
const Message = mongoose.model('Message');
const Notification = mongoose.model('Notification');

// Admin - Récupérer les messages des utilisateurs
router.get('/admin/messages', async (req, res) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) {
      return res.status(401).json({ success: false, error: 'Non autorisé' });
    }
    
    const decoded = jwt.verify(token, process.env.JWT_SECRET || 'agrismart_secret');
    if (decoded.role !== 'admin') {
      return res.status(403).json({ success: false, error: 'Accès réservé aux administrateurs' });
    }
    
    const messages = await Message.find().sort({ createdAt: -1 });
    res.json({ success: true, notifications: messages });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Admin - Marquer un message comme reçu
router.put('/admin/messages/:id/received', async (req, res) => {
  try {
    await Message.findByIdAndUpdate(req.params.id, { receivedByAdmin: true });
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Utilisateur - Récupérer ses notifications
router.get('/me', async (req, res) => {
  try {
    const token = req.headers.authorization?.split(' ')[1];
    if (!token) {
      return res.status(401).json({ success: false, error: 'Non autorisé' });
    }
    
    jwt.verify(token, process.env.JWT_SECRET || 'agrismart_secret');
    const notifications = await Notification.find().sort({ createdAt: -1 });
    res.json({ success: true, notifications });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Utilisateur - Marquer une notification comme lue
router.put('/:id/received', async (req, res) => {
  try {
    await Notification.findByIdAndUpdate(req.params.id, { $addToSet: { receivedBy: 'user' } });
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Envoyer un message à l'admin (utilisateur)
router.post('/messages', async (req, res) => {
  try {
    const { subject, message, fromUserId, fromUserName, fromUserEmail } = req.body;
    const newMessage = new Message({
      subject,
      message,
      fromUserId,
      fromUserName,
      fromUserEmail,
      receivedByAdmin: false,
    });
    await newMessage.save();
    res.json({ success: true, message: 'Message envoyé avec succès' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

module.exports = router;