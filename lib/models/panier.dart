import 'package:pharmamobile/models/produit.dart';

class Panier {
  final int id;
  List<FactureItem> factureItems;
  final double total;
  final String statut;

  Panier({
    required this.id,
    required this.factureItems,
    required this.total,
    required this.statut,
  });

  factory Panier.fromJson(Map<String, dynamic> json) {
    return Panier(
      id: json['id'],
      factureItems:
          (json['factureItems'] as List<dynamic>)
              .map((e) => FactureItem.fromJson(e))
              .toList(),
      total: (json['total'] as num).toDouble(),
      statut: json['statut'] ?? '',
    );
  }
}

class FactureItem {
  final int id;
  final Produit produit;
  final int quantite;

  FactureItem({
    required this.id,
    required this.produit,
    required this.quantite,
  });

  factory FactureItem.fromJson(Map<String, dynamic> json) {
    return FactureItem(
      id: json['id'] as int,
      quantite: json['quantite'] as int,
      produit: Produit.fromJson(json['produit'] as Map<String, dynamic>),
    );
  }
}
