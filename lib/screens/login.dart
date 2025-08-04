import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pharmamobile/screens/commande_screen.dart';
import 'package:pharmamobile/services/auth.dart';
import 'register.dart'; // Assurez-vous que ce fichier existe bien dans /screens ou autre dossier

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final emailController = TextEditingController();
  final motDePasseController = TextEditingController();
  bool isLoading = false;

  void login() async {
    setState(() => isLoading = true);
    final email = emailController.text.trim();
    final mdp = motDePasseController.text;

    try {
      final response = await http.post(
        Uri.parse("http://10.150.15.18:8080/api/utilisateurs/connexion"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"email": email, "motDePasse": mdp}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        // Afficher une boîte de dialogue de succès
        showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text("Connexion réussie"),
                content: const Text(
                  "Bienvenue ! Vous allez être redirigé vers vos commandes.",
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(
                        context,
                      ).pop(); // Fermer la boîte de dialogue
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
                          builder: (_) => CommandesScreen(userData: data),
                        ),
                      );
                    },
                    child: const Text("OK"),
                  ),
                ],
              ),
        );
      } else {
        // ❌ Connexion échouée
        showDialog(
          context: context,
          builder:
              (_) => AlertDialog(
                title: const Text("Erreur"),
                content: Text(
                  "Erreur ${response.statusCode} : ${response.body}",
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
              content: Text("Détail : $e"),
            ),
      );
    } finally {
      setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue[50],
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Connexion",
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 30),

              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: "Email",
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 15),

              TextField(
                controller: motDePasseController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: "Mot de passe",
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 25),

              ElevatedButton(
                onPressed: isLoading ? null : login,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child:
                    isLoading
                        ? const CircularProgressIndicator(
                          color: Color.fromARGB(255, 255, 255, 255),
                        )
                        : const Text("Se connecter"),
              ),
              const SizedBox(height: 15),

              TextButton(
                onPressed: () {
                  // Navigation vers l’écran d’inscription
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (_) =>
                              const Register(), // RegisterScreen doit être défini dans Register.dart
                    ),
                  );
                },
                child: const Text("Pas encore de compte ? Inscrivez-vous"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
