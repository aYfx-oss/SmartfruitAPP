import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'dart:io';

import '../auth/auth_service.dart';
import 'profile_page.dart';
import 'voice_assistant_page.dart';
import 'ai_info_page.dart';
import 'help_page.dart';
import 'about_page.dart';
import 'history_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  late AnimationController _pageController;
  late AnimationController _logoController;

  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _logoPulse;

  final AuthService _auth = AuthService();

  // ⭐ VARIABLES POUR L'IA
  Interpreter? _interpreter;
  List<String> _labels = [];
  File? _selectedImage;
  String _predictionResult = '';
  bool _isModelLoaded = false;
  bool _isClassifying = false;

  @override
  void initState() {
    super.initState();

    // 🎬 Animation d'entrée page
    _pageController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation =
        CurvedAnimation(parent: _pageController, curve: Curves.easeIn);

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _pageController, curve: Curves.easeOut),
    );

    // 🍏 Animation pulse logo
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _logoPulse = Tween<double>(begin: 1.0, end: 1.06).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.easeInOut),
    );

    _pageController.forward();

    // ⭐ CHARGER LE MODÈLE IA
    _loadModel();
    _loadLabels();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _logoController.dispose();
    _interpreter?.close();
    super.dispose();
  }

  // ⭐ 1️⃣ CHARGER LE MODÈLE TFLITE
  Future<void> _loadModel() async {
    try {
      _interpreter = await Interpreter.fromAsset('assets/model.tflite');
      setState(() {
        _isModelLoaded = true;
      });
      print('✅ Modèle chargé avec succès !');
    } catch (e) {
      print('❌ Erreur de chargement du modèle : $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur : Impossible de charger le modèle')),
        );
      }
    }
  }

  // ⭐ 2️⃣ CHARGER LES LABELS
  Future<void> _loadLabels() async {
    try {
      final labelsData = await rootBundle.loadString('assets/labels.txt');
      setState(() {
        _labels = labelsData
            .split('\n')
            .where((label) => label.trim().isNotEmpty)
            .toList();
      });
      print('✅ Labels chargés : ${_labels.length} classes');
    } catch (e) {
      print('❌ Erreur de chargement des labels : $e');
    }
  }

  // ⭐ 3️⃣ PRENDRE/CHOISIR UNE IMAGE
  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);

    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
        _predictionResult = '';
        _isClassifying = true;
      });
      await _classifyImage(_selectedImage!);
      setState(() {
        _isClassifying = false;
      });
    }
  }

  // ⭐ 4️⃣ CLASSIFIER L'IMAGE
  Future<void> _classifyImage(File imageFile) async {
    if (_interpreter == null || _labels.isEmpty) {
      print('❌ Modèle ou labels non chargés');
      return;
    }

    try {
      final imageBytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(imageBytes);

      if (image == null) {
        print('❌ Impossible de décoder l\'image');
        return;
      }

      img.Image resizedImage = img.copyResize(image, width: 224, height: 224);

      var input = List.generate(
        224,
        (y) => List.generate(
          224,
          (x) {
            final pixel = resizedImage.getPixel(x, y);
            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      );

      var output =
          List.filled(1 * _labels.length, 0.0).reshape([1, _labels.length]);

      _interpreter!.run([input], output);

      List<double> probabilities = output[0];
      double maxProb = probabilities.reduce((a, b) => a > b ? a : b);
      int maxIndex = probabilities.indexOf(maxProb);

      double confidence = maxProb * 100;

      setState(() {
        _predictionResult =
            '🍎 ${_labels[maxIndex]}\n📊 Confiance: ${confidence.toStringAsFixed(1)}%';
      });

      // ⭐⭐⭐ SAUVEGARDER DANS L'HISTORIQUE ⭐⭐⭐
      await _saveScanToHistory(
        _labels[maxIndex],
        maxProb,
        imageFile.path,
      );

      print(
          '✅ Prédiction : ${_labels[maxIndex]} (${confidence.toStringAsFixed(2)}%)');
    } catch (e) {
      print('❌ Erreur de classification : $e');
      setState(() {
        _predictionResult = '❌ Erreur de classification';
      });
    }
  }

  // ⭐ 5️⃣ SAUVEGARDER LE SCAN DANS L'HISTORIQUE
  Future<void> _saveScanToHistory(
      String fruitName, double confidence, String? imagePath) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('scan_history')
          .add({
        'fruitName': fruitName,
        'confidence': confidence,
        'imagePath': imagePath,
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('✅ Scan sauvegardé dans l\'historique');
    } catch (e) {
      print('❌ Erreur de sauvegarde : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),

      // 🔝 APP BAR
      appBar: AppBar(
        title: const Text('SmartFruit 🍎'),
        centerTitle: true,
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Icon(
            user?.emailVerified == true ? Icons.verified : Icons.error_outline,
            color: Colors.white,
            size: 22,
          ),
          const SizedBox(width: 8),
        ],
      ),

      // ⭐⭐⭐ DRAWER (MENU LATÉRAL) ⭐⭐⭐
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            // 🎨 HEADER DU DRAWER
            DrawerHeader(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.green.shade400, Colors.green.shade600],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Colors.green),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    user?.displayName ?? 'SmartFruit User',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    user?.email ?? 'user@smartfruit.com',
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                ],
              ),
            ),

            // 🏠 ACCUEIL
            ListTile(
              leading: Icon(Icons.home, color: Colors.green),
              title: Text('Accueil'),
              onTap: () {
                Navigator.pop(context);
              },
            ),

            // 📜 HISTORIQUE DES SCANS
            ListTile(
              leading: Icon(Icons.history, color: Colors.teal),
              title: Text('Historique des scans'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HistoryPage()),
                );
              },
            ),

            // 🧠 INTELLIGENCE ARTIFICIELLE
            ListTile(
              leading: Icon(Icons.psychology, color: Colors.blue),
              title: Text('Intelligence Artificielle'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AIInfoPage()),
                );
              },
            ),

            // 🎙️ ASSISTANT VOCAL
            ListTile(
              leading: Icon(Icons.mic, color: Colors.deepPurple),
              title: Text('Assistant Vocal'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ChatbotPage()),
                );
              },
            ),

            // 💡 AIDE & SUPPORT
            ListTile(
              leading: Icon(Icons.help_outline, color: Colors.orange),
              title: Text('Aide & Support'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => HelpPage()),
                );
              },
            ),

            // 📖 À PROPOS
            ListTile(
              leading: Icon(Icons.info_outline, color: Colors.purple),
              title: Text('À Propos'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => AboutPage()),
                );
              },
            ),

            Divider(),

            // 👤 PROFIL
            ListTile(
              leading: Icon(Icons.person, color: Colors.grey),
              title: Text('Profil'),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ProfilePage()),
                );
              },
            ),

            // 🚪 DÉCONNEXION
            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text('Déconnexion'),
              onTap: () async {
                Navigator.pop(context);
                await _auth.signOut();
              },
            ),
          ],
        ),
      ),

      // 📦 BODY
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 🍏 LOGO + HEADER
                Row(
                  children: [
                    ScaleTransition(
                      scale: _logoPulse,
                      child: Image.asset(
                        'assets/logo1.png',
                        width: 55,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Analyse intelligente des fruits',
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Basée sur l\'Intelligence Artificielle',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // ⭐ AFFICHAGE DE L'IMAGE ET RÉSULTAT
                if (_selectedImage != null) ...[
                  Center(
                    child: Container(
                      width: double.infinity,
                      constraints: BoxConstraints(maxHeight: 300),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.green, width: 3),
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.file(_selectedImage!, fit: BoxFit.cover),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Résultat ou Chargement
                  if (_isClassifying)
                    Center(
                      child: Column(
                        children: [
                          CircularProgressIndicator(color: Colors.green),
                          SizedBox(height: 10),
                          Text('🧠 Analyse en cours...',
                              style: TextStyle(color: Colors.grey)),
                        ],
                      ),
                    )
                  else if (_predictionResult.isNotEmpty)
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Colors.green.shade100, Colors.green.shade50],
                        ),
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: Colors.green, width: 2),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _predictionResult,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade800,
                            ),
                          ),
                          SizedBox(height: 10),
                          ElevatedButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedImage = null;
                                _predictionResult = '';
                              });
                            },
                            icon: Icon(Icons.refresh),
                            label: Text('Nouvelle analyse'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 24),
                ],

                // ⭐ BOUTONS CAMÉRA / GALERIE
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isModelLoaded
                            ? () {
                                HapticFeedback.lightImpact();
                                _pickImage(ImageSource.camera);
                              }
                            : null,
                        icon: Icon(Icons.camera_alt, size: 28),
                        label:
                            Text('📸 Caméra', style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _isModelLoaded
                            ? () {
                                HapticFeedback.lightImpact();
                                _pickImage(ImageSource.gallery);
                              }
                            : null,
                        icon: Icon(Icons.photo_library, size: 28),
                        label:
                            Text('🖼️ Galerie', style: TextStyle(fontSize: 16)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Statut du modèle
                if (!_isModelLoaded)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Center(
                      child: Text(
                        '⏳ Chargement du modèle IA...',
                        style: TextStyle(color: Colors.orange, fontSize: 14),
                      ),
                    ),
                  ),

                const SizedBox(height: 28),

                // 🎙️ CARTE ASSISTANT VOCAL
                _MainActionCard(
                  icon: Icons.mic,
                  title: 'Assistant Vocal',
                  subtitle: 'Posez vos questions sur les fruits',
                  color: Colors.deepPurple,
                  onTap: () {
                    HapticFeedback.lightImpact();
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChatbotPage(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 26),

                // 🧠 IA
                const Text(
                  'Modèles IA utilisés',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),

                Row(
                  children: const [
                    Expanded(
                      child: _SmallCard(
                        icon: Icons.image,
                        title: 'CNN',
                        subtitle: 'Images',
                        color: Colors.green,
                        isDefault: true,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _SmallCard(
                        icon: Icons.memory,
                        title: 'ANN',
                        subtitle: 'Données',
                        color: Colors.blue,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: _SmallCard(
                        icon: Icons.timeline,
                        title: 'RNN',
                        subtitle: 'Historique',
                        color: Colors.orange,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                const Text(
                  "Chaque modèle est utilisé selon le type de données analysées.",
                  style: TextStyle(fontSize: 13, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 🔹 CARTE PRINCIPALE
class _MainActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final VoidCallback onTap;

  const _MainActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            colors: [color, color.withOpacity(0.85)],
          ),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.35),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: Colors.white, size: 40),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 🔹 PETITES CARTES IA
class _SmallCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;
  final bool isDefault;

  const _SmallCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    this.isDefault = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          if (isDefault) ...[
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Text(
                "Par défaut",
                style: TextStyle(fontSize: 10, color: Colors.green),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
