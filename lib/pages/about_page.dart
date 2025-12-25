import 'package:flutter/material.dart';

class AboutPage extends StatefulWidget {
  const AboutPage({super.key});

  @override
  State<AboutPage> createState() => _AboutPageState();
}

class _AboutPageState extends State<AboutPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      appBar: AppBar(
        title: const Text('À Propos 📖'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Logo et Nom de l'app
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.green.withOpacity(0.3),
                            blurRadius: 20,
                            spreadRadius: 5,
                          ),
                        ],
                      ),
                      child: Image.asset('assets/logo1.png', width: 80),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'SmartFruit',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Version 1.0.0',
                      style: TextStyle(color: Colors.grey[600], fontSize: 16),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Description
              _SectionTitle('🍎 Notre Mission'),
              const SizedBox(height: 12),
              _InfoCard(
                child: Text(
                  'SmartFruit révolutionne l\'analyse des fruits grâce à '
                  'l\'intelligence artificielle. Notre application utilise des '
                  'réseaux neuronaux avancés pour identifier, analyser et fournir '
                  'des informations nutritionnelles précises sur vos fruits.',
                  style: TextStyle(fontSize: 15, height: 1.6),
                ),
              ),

              const SizedBox(height: 24),

              // Fonctionnalités
              _SectionTitle('✨ Fonctionnalités'),
              const SizedBox(height: 12),
              _InfoCard(
                child: Column(
                  children: [
                    _FeatureRow(
                        Icons.camera_alt, 'Analyse par image', Colors.green),
                    Divider(),
                    _FeatureRow(
                        Icons.mic, 'Assistant vocal IA', Colors.deepPurple),
                    Divider(),
                    _FeatureRow(
                        Icons.psychology, 'Modèles IA avancés', Colors.blue),
                    Divider(),
                    _FeatureRow(Icons.restaurant,
                        'Informations nutritionnelles', Colors.orange),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Technologies
              _SectionTitle('🔧 Technologies Utilisées'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  _TechChip('Flutter', Colors.blue),
                  _TechChip('TensorFlow Lite', Colors.orange),
                  _TechChip('Firebase', Colors.amber),
                  _TechChip('Gemini AI', Colors.purple),
                  _TechChip('CNN/ANN/RNN', Colors.green),
                ],
              ),

              const SizedBox(height: 24),

              // Équipe
              _SectionTitle('👥 Développé par'),
              const SizedBox(height: 12),
              _InfoCard(
                child: Column(
                  children: [
                    ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.green,
                        child: Icon(Icons.person, color: Colors.white),
                      ),
                      title: Text('Équipe SmartFruit',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('Baroukh Ayoub - Nouasria Akram'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Contact
              _SectionTitle('📞 Contactez-nous'),
              const SizedBox(height: 12),
              _InfoCard(
                child: Column(
                  children: [
                    _ContactRow(Icons.email, 'contact@smartfruit.com'),
                    Divider(),
                    _ContactRow(Icons.web, 'www.smartfruit.com'),
                    Divider(),
                    _ContactRow(Icons.phone, '+212 5 23 29 29 08'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Boutons d'action
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                              content: Text('⭐ Merci pour votre soutien !')),
                        );
                      },
                      icon: Icon(Icons.star),
                      label: Text('Évaluer'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.amber,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('📤 Partage en cours...')),
                        );
                      },
                      icon: Icon(Icons.share),
                      label: Text('Partager'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Mentions légales
              Center(
                child: Column(
                  children: [
                    TextButton(
                      onPressed: () {
                        _showDialog(context, 'Conditions d\'utilisation',
                            'Les CGU de SmartFruit seront affichées ici.');
                      },
                      child: Text('Conditions d\'utilisation'),
                    ),
                    TextButton(
                      onPressed: () {
                        _showDialog(context, 'Politique de confidentialité',
                            'Notre politique de confidentialité sera affichée ici.');
                      },
                      child: Text('Politique de confidentialité'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              Center(
                child: Text(
                  '© 2024 SmartFruit. Tous droits réservés.',
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _SectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.black87,
      ),
    );
  }

  Widget _InfoCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _FeatureRow(IconData icon, String text, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Text(
            text,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _TechChip(String label, Color color) {
    return Chip(
      label: Text(label, style: TextStyle(color: Colors.white)),
      backgroundColor: color,
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _ContactRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: Colors.green, size: 24),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 15),
            ),
          ),
        ],
      ),
    );
  }

  void _showDialog(BuildContext context, String title, String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(content),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Fermer'),
          ),
        ],
      ),
    );
  }
}
