import 'package:flutter/material.dart';
import '../models/produit.dart';

class DetailsProduit extends StatelessWidget {
  final Produit produit;

  const DetailsProduit({super.key, required this.produit});

  @override
  Widget build(BuildContext context) {
    final imageUrl =
        produit.imagePath.isNotEmpty
            ? 'http://10.150.15.18:8080${produit.imagePath}'
            : null;

    return Scaffold(
      appBar: AppBar(title: Text(produit.nom), backgroundColor: Colors.green),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (imageUrl != null)
                  Image.network(
                    imageUrl,
                    height: 250, // Taille normale augmentée
                    width: double.infinity,
                    fit: BoxFit.contain, // Ne coupe pas l’image
                    errorBuilder:
                        (context, error, stackTrace) =>
                            const Icon(Icons.image_not_supported, size: 100),
                  ),
                const SizedBox(height: 20),
                Text(
                  produit.nom,
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  "Prix : ${produit.prixUnitaire.toStringAsFixed(0)} FCFA",
                  style: const TextStyle(fontSize: 30, color: Colors.green),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
                Text(
                  produit.description,
                  style: const TextStyle(fontSize: 20),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 10),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
