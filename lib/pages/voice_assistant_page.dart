import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:flutter_tts/flutter_tts.dart';

class ChatbotPage extends StatefulWidget {
  const ChatbotPage({super.key});

  @override
  State<ChatbotPage> createState() => _ChatbotPageState();
}

class _ChatbotPageState extends State<ChatbotPage> {
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, String>> _messages = [];
  final ScrollController _scrollController = ScrollController();

  late stt.SpeechToText _speech;
  late FlutterTts _flutterTts;
  bool _isListening = false;
  bool _isSpeaking = false;
  bool _isLoading = false;

  String? _apiKey;

  // ✅ MODÈLE STABLE
  static const String _apiUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  @override
  void initState() {
    super.initState();
    _initializeServices();
  }

  Future<void> _initializeServices() async {
    print('🤖 INITIALISATION GEMINI API REST');

    // Récupère la clé API depuis .env
    _apiKey = dotenv.env['GEMINI_API_KEY'];

    if (_apiKey == null || _apiKey!.isEmpty) {
      print('❌ GEMINI_API_KEY non trouvée dans .env');
      if (mounted) {
        _showErrorDialog(
          'Clé API manquante',
          'Veuillez configurer GEMINI_API_KEY dans le fichier .env',
        );
      }
      return;
    }

    print('✅ Clé API détectée: ${_apiKey!.substring(0, 10)}...');

    // Initialise Speech-to-Text
    _speech = stt.SpeechToText();
    bool available = await _speech.initialize(
      onError: (error) => print('❌ Erreur STT: $error'),
      onStatus: (status) => print('🎤 Statut STT: $status'),
    );

    if (available) {
      print('✅ Speech-to-Text initialisé');
    } else {
      print('⚠️ Speech-to-Text non disponible');
    }

    // Initialise Text-to-Speech
    _flutterTts = FlutterTts();
    await _flutterTts.setLanguage('fr-FR');
    await _flutterTts.setPitch(1.0);
    await _flutterTts.setSpeechRate(0.5);

    _flutterTts.setCompletionHandler(() {
      setState(() => _isSpeaking = false);
      print('✅ TTS terminé');
    });

    _flutterTts.setErrorHandler((msg) {
      print('❌ Erreur TTS: $msg');
      setState(() => _isSpeaking = false);
    });

    print('✅ Text-to-Speech initialisé');
    print('✅ Tous les services sont prêts');
  }

  Future<void> _sendMessage(String message) async {
    if (message.trim().isEmpty) {
      print('⚠️ Message vide, ignoré');
      return;
    }

    if (_apiKey == null || _apiKey!.isEmpty) {
      _showErrorDialog('Erreur', 'Clé API non configurée');
      return;
    }

    // Ajoute le message de l'utilisateur
    setState(() {
      _messages.add({'role': 'user', 'text': message});
      _isLoading = true;
    });

    _messageController.clear();
    _scrollToBottom();

    try {
      print('📤 Envoi requête API REST vers Gemini...');
      print(
          '   Message: ${message.substring(0, message.length > 50 ? 50 : message.length)}...');

      final response = await http.post(
        Uri.parse('$_apiUrl?key=$_apiKey'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {'text': message}
              ]
            }
          ],
          'generationConfig': {
            'temperature': 0.7,
            'topK': 40,
            'topP': 0.95,
            'maxOutputTokens': 1024,
          },
          'safetySettings': [
            {
              'category': 'HARM_CATEGORY_HARASSMENT',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
            {
              'category': 'HARM_CATEGORY_HATE_SPEECH',
              'threshold': 'BLOCK_MEDIUM_AND_ABOVE'
            },
          ]
        }),
      );

      print('📥 Statut de la réponse: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Vérifie si la réponse contient du contenu
        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null &&
            data['candidates'][0]['content']['parts'].isNotEmpty) {
          final content = data['candidates'][0]['content']['parts'][0]['text'];

          print('✅ Réponse reçue (${content.length} caractères)');
          print(
              '   Aperçu: ${content.substring(0, content.length > 100 ? 100 : content.length)}...');

          setState(() {
            _messages.add({'role': 'bot', 'text': content});
            _isLoading = false;
          });

          _scrollToBottom();

          // Prononce la réponse
          await _speak(content);
        } else {
          throw Exception('Réponse invalide de l\'API');
        }
      } else {
        print('❌ Erreur API: ${response.statusCode}');
        print('   Corps: ${response.body}');
        throw Exception('Erreur API ${response.statusCode}: ${response.body}');
      }
    } catch (e) {
      print('❌ Erreur lors de l\'envoi du message: $e');

      setState(() {
        _messages.add({
          'role': 'bot',
          'text':
              'Désolé, une erreur est survenue. Veuillez réessayer dans quelques instants.'
        });
        _isLoading = false;
      });

      _scrollToBottom();
    }
  }

  Future<void> _speak(String text) async {
    if (_isSpeaking) {
      await _flutterTts.stop();
    }

    setState(() => _isSpeaking = true);
    print('🔊 Prononciation du texte...');

    try {
      await _flutterTts.speak(text);
    } catch (e) {
      print('❌ Erreur lors de la prononciation: $e');
      setState(() => _isSpeaking = false);
    }
  }

  void _startListening() async {
    if (!_isListening) {
      print('🎤 Démarrage de l\'écoute...');
      bool available = await _speech.initialize();

      if (available) {
        setState(() => _isListening = true);

        _speech.listen(
          onResult: (result) {
            setState(() {
              _messageController.text = result.recognizedWords;

              if (result.finalResult) {
                print(
                    '✅ Reconnaissance vocale terminée: ${result.recognizedWords}');
                _isListening = false;
                _sendMessage(result.recognizedWords);
              }
            });
          },
          listenFor: const Duration(seconds: 30),
          pauseFor: const Duration(seconds: 3),
          partialResults: true,
          onSoundLevelChange: (level) {
            // Optionnel: visualiser le niveau sonore
          },
        );
      } else {
        print('❌ Reconnaissance vocale non disponible');
        _showErrorDialog(
          'Microphone',
          'La reconnaissance vocale n\'est pas disponible sur cet appareil',
        );
      }
    }
  }

  void _stopListening() {
    if (_isListening) {
      print('🛑 Arrêt de l\'écoute');
      _speech.stop();
      setState(() => _isListening = false);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _showErrorDialog(String title, String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    _speech.stop();
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Assistant IA'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        elevation: 2,
      ),
      body: Column(
        children: [
          // Liste des messages
          Expanded(
            child: _messages.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.chat_bubble_outline,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Posez-moi une question !',
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isUser = message['role'] == 'user';

                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isUser ? Colors.green : Colors.grey[300],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.75,
                          ),
                          child: Text(
                            message['text']!,
                            style: TextStyle(
                              color: isUser ? Colors.white : Colors.black,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Indicateur de chargement
          if (_isLoading)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'L\'assistant réfléchit...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),

          // Zone de saisie
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.3),
                  blurRadius: 5,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Bouton micro
                  IconButton(
                    icon: Icon(
                      _isListening ? Icons.mic : Icons.mic_none,
                      color: _isListening ? Colors.red : Colors.green,
                      size: 28,
                    ),
                    onPressed: _isListening ? _stopListening : _startListening,
                    tooltip: _isListening
                        ? 'Arrêter l\'écoute'
                        : 'Activer la reconnaissance vocale',
                  ),

                  // Champ de texte
                  Expanded(
                    child: TextField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        hintText: 'Posez votre question...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey[100],
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 10,
                        ),
                      ),
                      onSubmitted: _sendMessage,
                      textInputAction: TextInputAction.send,
                    ),
                  ),

                  const SizedBox(width: 8),

                  // Bouton d'envoi
                  IconButton(
                    icon: const Icon(
                      Icons.send,
                      color: Colors.green,
                      size: 28,
                    ),
                    onPressed: () => _sendMessage(_messageController.text),
                    tooltip: 'Envoyer le message',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
