import 'produit.dart';

class Commande {
  final int id;
  final DateTime dateCommande;
  final String nomClient;
  final List<Produit> produits;

  Commande({
    required this.id,
    required this.dateCommande,
    required this.nomClient,
    required this.produits,
  });

  factory Commande.fromJson(Map<String, dynamic> json) {
    var produitsJson = json['lignes'] as List<dynamic>? ?? [];
    List<Produit> produits =
        produitsJson
            .map((ligne) => Produit.fromJson(ligne['produit']))
            .toList();

    return Commande(
      id: json['id'],
      dateCommande: DateTime.parse(json['dateCommande']),
      nomClient: json['nomClient'],
      produits: produits,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dateCommande': dateCommande.toIso8601String(),
      'nomClient': nomClient,
      'produits': produits.map((p) => p.toJson()).toList(),
    };
  }
}
