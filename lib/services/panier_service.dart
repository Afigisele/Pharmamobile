import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:pharmamobile/models/panier.dart';
import '../models/produit.dart';

class PanierService {
  static const String baseUrl = 'http://10.150.15.18:8080/api/produits';
  final logger = Logger();

  Future<List<Produit>> getProduits() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      return (jsonDecode(response.body) as List<dynamic>)
          .map((e) => Produit.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      logger.e("Erreur serveur : ${response.body}");
      throw Exception('Erreur serveur : ${response.statusCode}');
    }
  }

  // Récupérer ou créer le panier actif
  Future<Panier> getPanierActif(int utilisateurId) async {
    final url = Uri.parse('$baseUrl/utilisateur/$utilisateurId');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final jsonData = jsonDecode(response.body);
      return Panier.fromJson(
        jsonData,
      ); // Assure-toi d’avoir un Panier.fromJson()
    } else {
      throw Exception('Impossible de charger le panier');
    }
  }

  // Ajouter produit au panier
  Future<void> ajouterProduitAuPanier({
    required int panierId,
    required int produitId,
    required int quantite,
  }) async {
    final url = Uri.parse('$baseUrl/$panierId/ajouter/$produitId/$quantite');
    final response = await http.post(url);
    if (response.statusCode != 200) {
      throw Exception('Échec de l’ajout au panier');
    }
  }
}
