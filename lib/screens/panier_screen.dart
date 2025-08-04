import 'package:flutter/material.dart';
import '../models/panier_item.dart';

class PanierScreen extends StatefulWidget {
  final List<PanierItem> panier;

  const PanierScreen({super.key, required this.panier});

  @override
  State<PanierScreen> createState() => _PanierScreenState();
}

class _PanierScreenState extends State<PanierScreen> {
  void _increment(PanierItem item) {
    setState(() {
      item.quantite++;
    });
  }

  void _decrement(PanierItem item) {
    setState(() {
      if (item.quantite > 1) {
        item.quantite--;
      } else {
        widget.panier.remove(item);
      }
    });
  }

  double _calculerTotal() {
    return widget.panier.fold(
      0.0,
      (total, item) => total + item.produit.prixUnitaire * item.quantite,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mon Panier"),
        backgroundColor: Colors.green,
      ),
      body:
          widget.panier.isEmpty
              ? const Center(child: Text("Votre panier est vide."))
              : Column(
                children: [
                  Expanded(
                    child: ListView.builder(
                      itemCount: widget.panier.length,
                      itemBuilder: (context, index) {
                        final item = widget.panier[index];
                        return ListTile(
                          leading: Image.network(
                            'http://10.150.15.18:8080${item.produit.imagePath}',
                            width: 50,
                            errorBuilder:
                                (_, __, ___) =>
                                    const Icon(Icons.image_not_supported),
                          ),
                          title: Text(item.produit.nom),
                          subtitle: Text(
                            'Quantité : ${item.quantite} | ${item.produit.prixUnitaire.toInt()} FCFA',
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.remove),
                                onPressed: () => _decrement(item),
                              ),
                              Text('${item.quantite}'),
                              IconButton(
                                icon: const Icon(Icons.add),
                                onPressed: () => _increment(item),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(
                          "Total : ${_calculerTotal().toInt()} FCFA",
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(height: 10),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: () {
                              // TODO: appel API pour enregistrer la commande
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Commande passée avec succès !",
                                  ),
                                ),
                              );
                            },
                            child: const Text("Passer commande"),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }
}
