import 'package:flutter/material.dart';

class HelpPage extends StatefulWidget {
  const HelpPage({super.key});

  @override
  State<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends State<HelpPage>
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
        title: const Text('Aide & Support 💡'),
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
              // En-tête
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.blue.shade400, Colors.blue.shade600],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.blue.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.help_outline, color: Colors.white, size: 50),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Besoin d\'aide ?',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Nous sommes là pour vous aider',
                            style:
                                TextStyle(color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Guide de démarrage
              _SectionTitle('🚀 Guide de démarrage'),
              const SizedBox(height: 12),
              _GuideCard(
                icon: Icons.camera_alt,
                title: '1. Scanner un fruit',
                description:
                    'Appuyez sur le bouton caméra ou galerie sur la page d\'accueil. '
                    'Prenez une photo claire du fruit ou sélectionnez-en une depuis votre galerie.',
                color: Colors.green,
              ),
              const SizedBox(height: 12),
              _GuideCard(
                icon: Icons.analytics,
                title: '2. Analyse automatique',
                description:
                    'L\'IA analyse votre image et identifie le fruit automatiquement. '
                    'Les résultats s\'affichent avec un niveau de confiance.',
                color: Colors.blue,
              ),
              const SizedBox(height: 12),
              _GuideCard(
                icon: Icons.mic,
                title: '3. Utiliser l\'assistant vocal',
                description:
                    'Posez des questions sur les fruits en utilisant votre voix. '
                    'L\'assistant IA vous répondra instantanément.',
                color: Colors.deepPurple,
              ),

              const SizedBox(height: 28),

              // FAQ
              _SectionTitle('❓ Questions Fréquentes (FAQ)'),
              const SizedBox(height: 12),
              _FAQTile(
                question: 'Comment améliorer la précision ?',
                answer: 'Prenez des photos nettes avec un bon éclairage. '
                    'Cadrez bien le fruit et évitez les arrière-plans encombrés.',
              ),
              _FAQTile(
                question: 'Quels fruits sont supportés ?',
                answer:
                    'L\'application reconnaît 10 types de fruits : pommes, bananes, '
                    'oranges, raisins, fraises, pastèques, ananas, mangues, poires et kiwis.',
              ),
              _FAQTile(
                question: 'L\'application fonctionne-t-elle hors ligne ?',
                answer: 'L\'analyse d\'image fonctionne hors ligne. Cependant, '
                    'l\'assistant vocal nécessite une connexion Internet.',
              ),
              _FAQTile(
                question: 'Comment vérifier mon email ?',
                answer:
                    'Consultez votre boîte de réception et cliquez sur le lien '
                    'de vérification envoyé par SmartFruit.',
              ),

              const SizedBox(height: 28),

              // Tutoriels vidéo
              _SectionTitle('🎥 Tutoriels'),
              const SizedBox(height: 12),
              _TutorialCard(
                icon: Icons.play_circle_fill,
                title: 'Comment scanner un fruit ?',
                duration: '2 min',
                color: Colors.red,
              ),
              const SizedBox(height: 12),
              _TutorialCard(
                icon: Icons.play_circle_fill,
                title: 'Utiliser l\'assistant vocal',
                duration: '3 min',
                color: Colors.red,
              ),

              const SizedBox(height: 28),

              // Contact support
              _SectionTitle('📞 Contactez le support'),
              const SizedBox(height: 12),
              Container(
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
                child: Column(
                  children: [
                    ListTile(
                      leading: Icon(Icons.email, color: Colors.green),
                      title: Text('Email'),
                      subtitle: Text('support@smartfruit.com'),
                      trailing: Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // Logique pour ouvrir l'email
                      },
                    ),
                    Divider(),
                    ListTile(
                      leading: Icon(Icons.chat, color: Colors.blue),
                      title: Text('Chat en direct'),
                      subtitle: Text('Disponible 24/7'),
                      trailing: Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // Logique pour chat
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Envoyer un feedback
              Center(
                child: ElevatedButton.icon(
                  onPressed: () {
                    _showFeedbackDialog(context);
                  },
                  icon: Icon(Icons.feedback),
                  label: Text('Envoyer un feedback'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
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

  Widget _GuideCard({
    required IconData icon,
    required String title,
    required String description,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  description,
                  style: TextStyle(fontSize: 14, color: Colors.grey[700]),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _FAQTile({required String question, required String answer}) {
    return ExpansionTile(
      tilePadding: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      childrenPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      backgroundColor: Colors.white,
      collapsedBackgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      collapsedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      title: Text(
        question,
        style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
      ),
      children: [
        Text(
          answer,
          style: TextStyle(color: Colors.grey[700], height: 1.5),
        ),
      ],
    );
  }

  Widget _TutorialCard({
    required IconData icon,
    required String title,
    required String duration,
    required Color color,
  }) {
    return Container(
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
      child: Row(
        children: [
          Icon(icon, color: color, size: 40),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  duration,
                  style: TextStyle(color: Colors.grey[600], fontSize: 14),
                ),
              ],
            ),
          ),
          Icon(Icons.play_arrow, color: Colors.green),
        ],
      ),
    );
  }

  void _showFeedbackDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Envoyer un feedback'),
        content: TextField(
          maxLines: 5,
          decoration: InputDecoration(
            hintText: 'Votre message...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('✅ Feedback envoyé !')),
              );
            },
            child: Text('Envoyer'),
          ),
        ],
      ),
    );
  }
}
