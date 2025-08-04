import 'package:flutter/material.dart';

class CommandesScreen extends StatelessWidget {
  final Map<String, dynamic> userData;

  const CommandesScreen({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    // Tu pourras ici récupérer les commandes depuis l’API en fonction de userData["id"]
    return Scaffold(
      appBar: AppBar(title: const Text("Mes Commandes")),
      body: Center(
        child: Column(
          children: [
            const SizedBox(height: 20),
            Text("Bienvenue, ${userData["nom"]}"),
            const SizedBox(height: 20),
            const Text("Voici vos commandes (à implémenter)"),
            // Tu peux ici afficher une liste ListView.builder
          ],
        ),
      ),
    );
  }
}
