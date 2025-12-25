import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'auth_gate.dart';

class VerifyEmailPage extends StatefulWidget {
  const VerifyEmailPage({super.key});

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  bool _loading = false;

  Future<void> _checkEmailVerified() async {
    setState(() => _loading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    await user.reload();
    final refreshedUser = FirebaseAuth.instance.currentUser;

    if (refreshedUser != null && refreshedUser.emailVerified) {
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthGate()),
        (_) => false,
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Email non encore vérifié")),
      );
    }

    if (mounted) setState(() => _loading = false);
  }

  Future<void> _resendEmail() async {
    final user = FirebaseAuth.instance.currentUser;
    await user?.sendEmailVerification();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Email de vérification renvoyé")),
    );
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? "";

    return Scaffold(
      appBar: AppBar(
        title: const Text("Vérification email"),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.mark_email_unread, size: 80, color: Colors.green),
            const SizedBox(height: 20),
            const Text(
              "Vérifie ton adresse email",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(email, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            const Text(
              "Clique sur le lien reçu par email puis reviens ici.",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _resendEmail,
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              child: const Text("Renvoyer l'email"),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: _loading ? null : _checkEmailVerified,
              child: _loading
                  ? const CircularProgressIndicator()
                  : const Text("J'ai vérifié"),
            ),
          ],
        ),
      ),
    );
  }
}
