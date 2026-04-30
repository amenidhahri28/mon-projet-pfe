const express = require('express');
const mongoose = require('mongoose');
const cors = require('cors');
const dotenv = require('dotenv');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');

dotenv.config();

const app = express();

// Middleware
app.use(cors({ origin: '*', credentials: true }));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ==================== MODÈLES ====================

// Modèle User
const UserSchema = new mongoose.Schema({
  email: { type: String, required: true, unique: true, lowercase: true, trim: true },
  password: { type: String, required: true },
  nom: { type: String, required: true },
  prenom: { type: String },
  region: { type: String },
  cropType: { type: String },
  phone: { type: String },
  gender: { type: String },
  birthDate: { type: String },
  role: { type: String, enum: ['user', 'admin'], default: 'user' },
  createdAt: { type: Date, default: Date.now }
});
const User = mongoose.model('User', UserSchema);

// Modèle ResetCode (mot de passe oublié)
const ResetCodeSchema = new mongoose.Schema({
  email: { type: String, required: true },
  code: { type: String, required: true },
  expiresAt: { type: Date, required: true }
});
const ResetCode = mongoose.model('ResetCode', ResetCodeSchema);

// Modèle Message (utilisateur → admin)
const MessageSchema = new mongoose.Schema({
  subject: { type: String, required: true },
  message: { type: String, required: true },
  fromUserId: { type: String, required: true },
  fromUserName: { type: String, required: true },
  fromUserEmail: { type: String, required: true },
  receivedByAdmin: { type: Boolean, default: false },
  createdAt: { type: Date, default: Date.now }
});
const Message = mongoose.model('Message', MessageSchema);

// Modèle Notification (admin → utilisateur(s))
const NotificationSchema = new mongoose.Schema({
  title: { type: String, required: true },
  message: { type: String, required: true },
  type: { type: String, enum: ['info', 'urgent', 'saisonnier'], default: 'info' },
  targetUserId: { type: String, default: null },
  targetGroup: { type: String, default: 'tous' },
  isSent: { type: Boolean, default: true },
  sentBy: { type: String },
  receivedBy: [{ type: String }],
  createdAt: { type: Date, default: Date.now }
});
const Notification = mongoose.model('Notification', NotificationSchema);

// Modèle Diagnostic
const DiagnosticSchema = new mongoose.Schema({
  userId: { type: String, required: true },
  userEmail: { type: String, required: true },
  diseaseName: { type: String, required: true },
  type: { type: String },
  severity: { type: String },
  confidence: { type: Number },
  imagePath: { type: String },
  date: { type: Date, default: Date.now },
  treatment: { type: String },
  recommendations: { type: String },
  prevention: { type: String }
});
const Diagnostic = mongoose.model('Diagnostic', DiagnosticSchema);

// ==================== MIDDLEWARE AUTH ====================
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers['authorization'];
  const token = authHeader && authHeader.split(' ')[1];
  if (!token) return res.status(401).json({ error: 'Accès non autorisé' });
  jwt.verify(token, process.env.JWT_SECRET || 'agrismart_secret', (err, user) => {
    if (err) return res.status(403).json({ error: 'Token invalide' });
    req.user = user;
    next();
  });
};

// ==================== ROUTES AUTH ====================
app.post('/api/auth/register', async (req, res) => {
  try {
    const { email, password, nom, prenom, region, cropType, phone, gender, birthDate } = req.body;
    const existing = await User.findOne({ email });
    if (existing) return res.status(400).json({ success: false, error: 'Email déjà utilisé' });
    const hashed = await bcrypt.hash(password, 10);
    const user = new User({ email, password: hashed, nom, prenom, region, cropType, phone, gender, birthDate,
      role: email === 'amenidhahri2@gmail.com' ? 'admin' : 'user' });
    await user.save();
    const token = jwt.sign({ id: user._id, email: user.email, role: user.role },
      process.env.JWT_SECRET || 'agrismart_secret', { expiresIn: '7d' });
    res.json({ success: true, token, user: { id: user._id, email: user.email, nom: user.nom, role: user.role } });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.post('/api/auth/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    const user = await User.findOne({ email });
    if (!user) return res.status(400).json({ success: false, error: 'Email ou mot de passe incorrect' });
    const isValid = await bcrypt.compare(password, user.password);
    if (!isValid) return res.status(400).json({ success: false, error: 'Email ou mot de passe incorrect' });
    const token = jwt.sign({ id: user._id, email: user.email, role: user.role },
      process.env.JWT_SECRET || 'agrismart_secret', { expiresIn: '7d' });
    res.json({ success: true, token, user: { id: user._id, email: user.email, nom: user.nom, role: user.role } });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/auth/me', authenticateToken, async (req, res) => {
  try {
    const user = await User.findById(req.user.id).select('-password');
    if (!user) return res.status(404).json({ success: false, error: 'Utilisateur non trouvé' });
    res.json({ success: true, user });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// ==================== ROUTES PROFIL ====================
app.put('/api/auth/profile', authenticateToken, async (req, res) => {
  try {
    const { nom, prenom, region, cropType, phone, gender, birthDate, currentPassword, newPassword } = req.body;
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ success: false, error: 'Utilisateur non trouvé' });
    if (currentPassword && newPassword) {
      const isValid = await bcrypt.compare(currentPassword, user.password);
      if (!isValid) return res.status(400).json({ success: false, error: 'Mot de passe actuel incorrect' });
      user.password = await bcrypt.hash(newPassword, 10);
    }
    if (nom) user.nom = nom;
    if (prenom) user.prenom = prenom;
    if (region) user.region = region;
    if (cropType) user.cropType = cropType;
    if (phone) user.phone = phone;
    if (gender) user.gender = gender;
    if (birthDate) user.birthDate = birthDate;
    await user.save();
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.delete('/api/auth/account', authenticateToken, async (req, res) => {
  try {
    await User.findByIdAndDelete(req.user.id);
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// ==================== MOT DE PASSE OUBLIÉ ====================
app.post('/api/auth/forgot-password', async (req, res) => {
  try {
    const { email } = req.body;
    const user = await User.findOne({ email });
    if (!user) return res.status(404).json({ success: false, error: 'Email non trouvé' });
    const code = Math.floor(100000 + Math.random() * 900000).toString();
    await ResetCode.deleteMany({ email });
    await ResetCode.create({ email, code, expiresAt: new Date(Date.now() + 15 * 60 * 1000) });
    console.log(`📧 Code pour ${email}: ${code}`);
    res.json({ success: true, message: 'Code envoyé' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.post('/api/auth/reset-password', async (req, res) => {
  try {
    const { email, code, newPassword } = req.body;
    const resetCode = await ResetCode.findOne({ email, code });
    if (!resetCode) return res.status(400).json({ success: false, error: 'Code invalide' });
    if (resetCode.expiresAt < new Date()) return res.status(400).json({ success: false, error: 'Code expiré' });
    const hashed = await bcrypt.hash(newPassword, 10);
    await User.updateOne({ email }, { password: hashed });
    await ResetCode.deleteOne({ email, code });
    res.json({ success: true, message: 'Mot de passe réinitialisé' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// ==================== DIAGNOSTICS ====================
app.post('/api/diagnostics', authenticateToken, async (req, res) => {
  try {
    const { diseaseName, type, severity, confidence, imagePath, treatment, recommendations, prevention } = req.body;
    const diagnostic = new Diagnostic({
      userId: req.user.id, userEmail: req.user.email, diseaseName, type, severity,
      confidence, imagePath, treatment, recommendations, prevention, date: new Date()
    });
    await diagnostic.save();
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/diagnostics', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ success: false, error: 'Accès réservé aux administrateurs' });
    const diagnostics = await Diagnostic.find().sort({ date: -1 });
    res.json({ success: true, diagnostics });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// ==================== MESSAGES (utilisateur → admin) ====================
app.post('/api/messages', authenticateToken, async (req, res) => {
  try {
    const { subject, message } = req.body;
    if (!subject || !message) return res.status(400).json({ success: false, error: 'Sujet et message requis' });
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ success: false, error: 'Utilisateur non trouvé' });
    const newMessage = new Message({
      subject, message,
      fromUserId: user._id, fromUserName: user.nom, fromUserEmail: user.email,
      receivedByAdmin: false, createdAt: new Date()
    });
    await newMessage.save();
    res.json({ success: true, message: 'Message envoyé à l\'administrateur' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Route /feedback pour compatibilité Flutter
app.post('/feedback', authenticateToken, async (req, res) => {
  try {
    const { subject, message, type } = req.body;
    const user = await User.findById(req.user.id);
    if (!user) return res.status(404).json({ success: false, error: 'Utilisateur non trouvé' });
    const newMessage = new Message({
      subject: subject || 'Sans sujet',
      message: message || (type ? `Type: ${type}\n\n${req.body.message || ''}` : req.body.message || ''),
      fromUserId: user._id, fromUserName: user.nom, fromUserEmail: user.email,
      receivedByAdmin: false, createdAt: new Date()
    });
    await newMessage.save();
    res.json({ success: true, message: 'Message envoyé à l\'administrateur', saved: true });
  } catch (error) {
    console.error(error);
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/messages', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ success: false, error: 'Accès réservé aux administrateurs' });
    const messages = await Message.find().sort({ createdAt: -1 });
    res.json({ success: true, messages });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.put('/api/messages/:id/read', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ success: false, error: 'Accès réservé aux administrateurs' });
    await Message.findByIdAndUpdate(req.params.id, { receivedByAdmin: true });
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// ✅ ROUTE DELETE POUR MESSAGES (admin)
app.delete('/api/messages/:id', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ success: false, error: 'Accès réservé aux administrateurs' });
    }
    const messageId = req.params.id;
    const result = await Message.findByIdAndDelete(messageId);
    if (!result) {
      return res.status(404).json({ success: false, error: 'Message non trouvé' });
    }
    res.json({ success: true, message: 'Message supprimé' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// ==================== NOTIFICATIONS ====================
app.post('/api/notifications', authenticateToken, async (req, res) => {
  try {
    if (req.user.role !== 'admin') return res.status(403).json({ success: false, error: 'Accès réservé aux administrateurs' });
    const { title, message, type, targetUserId } = req.body;
    if (!title || !message) return res.status(400).json({ success: false, error: 'Titre et message requis' });
    const notification = new Notification({
      title, message, type: type || 'info',
      targetUserId: targetUserId || null, targetGroup: targetUserId ? 'user' : 'tous',
      isSent: true, sentBy: req.user.id, receivedBy: []
    });
    await notification.save();
    res.json({ success: true, message: 'Notification envoyée' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.get('/api/notifications/me', authenticateToken, async (req, res) => {
  try {
    const userId = req.user.id;
    const notifications = await Notification.find({
      $or: [{ targetUserId: null }, { targetUserId: userId }]
    }).sort({ createdAt: -1 });
    res.json({ success: true, notifications });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

app.put('/api/notifications/:id/read', authenticateToken, async (req, res) => {
  try {
    const notification = await Notification.findById(req.params.id);
    if (!notification) return res.status(404).json({ success: false, error: 'Notification non trouvée' });
    if (!notification.receivedBy.includes(req.user.id)) {
      notification.receivedBy.push(req.user.id);
      await notification.save();
    }
    res.json({ success: true });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// Suppression : admin tout / utilisateur seulement ses propres notifications personnelles
app.delete('/api/notifications/:id', authenticateToken, async (req, res) => {
  try {
    const notification = await Notification.findById(req.params.id);
    if (!notification) return res.status(404).json({ success: false, error: 'Notification non trouvée' });
    if (req.user.role === 'admin') {
      await Notification.findByIdAndDelete(req.params.id);
      return res.json({ success: true });
    }
    if (notification.targetUserId && notification.targetUserId === req.user.id) {
      await Notification.findByIdAndDelete(req.params.id);
      return res.json({ success: true });
    }
    return res.status(403).json({ success: false, error: 'Non autorisé' });
  } catch (error) {
    res.status(500).json({ success: false, error: error.message });
  }
});

// ==================== ROUTES DE TEST ====================
app.get('/', (req, res) => {
  res.json({ message: '🚀 API AgriSmart opérationnelle', version: '1.0.0' });
});

app.get('/api/auth/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date() });
});

// ==================== INITIALISATION ====================
async function initData() {
  console.log('🔧 Initialisation des données...');
  const adminExists = await User.findOne({ email: 'amenidhahri2@gmail.com' });
  if (!adminExists) {
    const hashed = await bcrypt.hash('amenidhahri2', 10);
    await User.create({ email: 'amenidhahri2@gmail.com', password: hashed, nom: 'Admin', role: 'admin' });
    console.log('✅ Admin créé: amenidhahri2@gmail.com / amenidhahri2');
  } else console.log('ℹ️ Admin existe déjà');
  const msgCount = await Message.countDocuments();
  if (msgCount === 0) {
    await Message.create({ subject: 'Message de test', message: 'Ceci est un message de test.', fromUserId: 'test123', fromUserName: 'Test', fromUserEmail: 'test@test.com' });
    console.log('✅ Message test créé');
  }
  const notifCount = await Notification.countDocuments();
  if (notifCount === 0) {
    await Notification.create([
      { title: 'Bienvenue sur AgriSmart', message: 'Découvrez nos outils', type: 'info', isSent: true, sentBy: 'admin' },
      { title: 'Alerte Mildiou', message: 'Risque élevé', type: 'urgent', isSent: true, sentBy: 'admin' }
    ]);
    console.log('✅ Notifications test créées');
  }
  console.log('✅ Initialisation terminée');
}

// ==================== DÉMARRAGE ====================
mongoose.connect(process.env.MONGO_URI || 'mongodb+srv://<user>:<password>@cluster.mongodb.net/agrismart?retryWrites=true&w=majority')
  .then(async () => {
    console.log('✅ Connecté à MongoDB');
    await initData();
    const PORT = process.env.PORT || 5001;
    app.listen(PORT, '0.0.0.0', () => {
      console.log(`\n🚀 Serveur démarré sur http://0.0.0.0:${PORT}`);
      console.log(`📱 API accessible sur http://192.168.100.31:${PORT}`);
    });
  })
  .catch(err => {
    console.error('❌ MongoDB:', err.message);
    process.exit(1);
  });