import 'package:flutter/material.dart';
import '../models/produit.dart';

class ProduitListItem extends StatelessWidget {
  final Produit produit;
  final VoidCallback onAddToCart;

  const ProduitListItem({
    super.key,
    required this.produit,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image du produit
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                produit.imagePath ?? "",
                height: 180,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 180,
                    color: Colors.grey[200],
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image, size: 60),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            // Infos
            Text(
              produit.nom,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text("Prix : ${produit.prixUnitaire} FCFA"),
            Text("Stock : ${produit.stock}"),
            const SizedBox(height: 8),
            // Bouton
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: onAddToCart,
                child: const Text("Ajouter au panier"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
