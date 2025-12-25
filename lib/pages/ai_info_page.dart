import 'package:flutter/material.dart';

class AIInfoPage extends StatefulWidget {
  const AIInfoPage({super.key});

  @override
  State<AIInfoPage> createState() => _AIInfoPageState();
}

class _AIInfoPageState extends State<AIInfoPage>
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
        title: const Text('Intelligence Artificielle 🧠'),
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
                    colors: [Colors.green.shade400, Colors.green.shade600],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.green.withOpacity(0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.psychology, color: Colors.white, size: 50),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: const [
                          Text(
                            'Modèles IA',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Technologie de pointe pour l\'analyse',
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

              // Description générale
              _SectionTitle('🤖 Comment ça fonctionne ?'),
              const SizedBox(height: 12),
              _InfoCard(
                child: Text(
                  'SmartFruit utilise trois types de réseaux neuronaux '
                  'pour analyser vos fruits avec une précision maximale. '
                  'Chaque modèle est spécialisé dans un type d\'analyse spécifique.',
                  style: TextStyle(fontSize: 15, height: 1.5),
                ),
              ),

              const SizedBox(height: 28),

              // CNN
              _SectionTitle('📷 CNN - Convolutional Neural Network'),
              const SizedBox(height: 12),
              _AIModelCard(
                icon: Icons.image,
                title: 'CNN',
                color: Colors.green,
                description: 'Analyse visuelle des fruits à partir d\'images. '
                    'Le CNN détecte les formes, couleurs et textures pour identifier '
                    'le type de fruit avec une précision de 96%.',
                features: [
                  '✓ Reconnaissance d\'images',
                  '✓ Détection de fraîcheur',
                  '✓ Analyse de qualité visuelle',
                ],
              ),

              const SizedBox(height: 20),

              // ANN
              _SectionTitle('🔢 ANN - Artificial Neural Network'),
              const SizedBox(height: 12),
              _AIModelCard(
                icon: Icons.memory,
                title: 'ANN',
                color: Colors.blue,
                description:
                    'Analyse des données nutritionnelles (poids, taille, couleur). '
                    'Prédit les valeurs caloriques et la composition nutritionnelle.',
                features: [
                  '✓ Analyse de données structurées',
                  '✓ Prédiction nutritionnelle',
                  '✓ Calcul calorique précis',
                ],
              ),

              const SizedBox(height: 20),

              // RNN
              _SectionTitle('📊 RNN - Recurrent Neural Network'),
              const SizedBox(height: 12),
              _AIModelCard(
                icon: Icons.timeline,
                title: 'RNN',
                color: Colors.orange,
                description: 'Analyse temporelle de l\'évolution du fruit. '
                    'Suit la maturation et prédit la durée de conservation optimale.',
                features: [
                  '✓ Analyse temporelle',
                  '✓ Prédiction de maturation',
                  '✓ Historique d\'évolution',
                ],
              ),

              const SizedBox(height: 28),

              // Statistiques
              _SectionTitle('📈 Performance des modèles'),
              const SizedBox(height: 12),
              _InfoCard(
                child: Column(
                  children: [
                    _StatRow('Précision CNN', '96%', Colors.green),
                    Divider(),
                    _StatRow('Précision ANN', '91%', Colors.blue),
                    Divider(),
                    _StatRow('Précision RNN', '88%', Colors.orange),
                  ],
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

  Widget _AIModelCard({
    required IconData icon,
    required String title,
    required Color color,
    required String description,
    required List<String> features,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 32),
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            description,
            style:
                TextStyle(fontSize: 15, height: 1.5, color: Colors.grey[700]),
          ),
          const SizedBox(height: 16),
          ...features.map((feature) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text(
                  feature,
                  style: TextStyle(fontSize: 14, color: Colors.grey[800]),
                ),
              )),
        ],
      ),
    );
  }

  Widget _StatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
