import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'login.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final emailController = TextEditingController();
  final telephoneController = TextEditingController();
  final motDePasseController = TextEditingController();
  bool isPasswordHidden = true;

  void register() async {
    final nom = nomController.text.trim();
    final prenom = prenomController.text.trim();
    final email = emailController.text.trim();
    final telephone = telephoneController.text.trim();
    final motDePasse = motDePasseController.text;

    try {
      final response = await http.post(
        Uri.parse("http://10.150.15.18:8080/api/utilisateurs/inscription"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "nom": nom,
          "prenom": prenom,
          "email": email,
          "telephone": telephone,
          "motDePasse": motDePasse,
        }),
      );

      if (response.statusCode == 200) {
        // Afficher une boîte de dialogue de succès
        showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text("Succès"),
                content: const Text(
                  "Inscription réussie, veuillez vous connecter.",
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context); // Ferme la boîte de dialogue
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (_) => const Login()),
                      );
                    },
                    child: const Text("OK"),
                  ),
                ],
              ),
        );
      } else {
        // Afficher une erreur d'inscription
        showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text("Erreur d'inscription"),
                content: Text(
                  "Erreur ${response.statusCode}: ${response.body}",
                ),
              ),
        );
      }
    } catch (e) {
      showDialog(
        context: context,
        builder:
            (_) => AlertDialog(
              title: const Text("Erreur réseau"),
              content: Text(
                "Impossible de se connecter au serveur. Détail: $e",
              ),
            ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Inscription")),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: "Nom"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: prenomController,
                decoration: const InputDecoration(labelText: "Prénom"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(labelText: "Email"),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: motDePasseController,
                obscureText: isPasswordHidden,
                decoration: InputDecoration(
                  labelText: "Mot de passe",
                  prefixIcon: const Icon(Icons.lock),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      isPasswordHidden
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        isPasswordHidden = !isPasswordHidden;
                      });
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: telephoneController,
                decoration: const InputDecoration(labelText: "Téléphone"),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: register,
                child: const Text("S'inscrire"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
