import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:pharmamobile/models/produit.dart';
import 'package:pharmamobile/models/panier.dart';

class ProduitService {
  static const String baseUrl = 'http://10.150.15.18:8080/api';

  Future<List<Produit>> getProduits() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/produits'));

      print("Réponse status : ${response.statusCode}");
      print("Réponse body : ${response.body}");

      if (response.statusCode == 200) {
        List<dynamic> jsonList = jsonDecode(response.body);
        print("Nombre de produits reçus : ${jsonList.length}");

        List<Produit> produits =
            jsonList.map((json) => Produit.fromJson(json)).toList();

        print("Produits parsés : $produits");

        return produits;
      } else {
        throw Exception('Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      print("Erreur de connexion : $e");
      throw Exception('Erreur de connexion : $e');
    }
  }

  Future<Panier> getPanierActif(int utilisateurId) async {
    final response = await http.get(
      Uri.parse('$baseUrl/utilisateur/$utilisateurId'),
    );

    if (response.statusCode == 200) {
      return Panier.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erreur lors de la récupération du panier');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/categories'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data is List) {
          if (data.isNotEmpty &&
              data.first is Map &&
              data.first.containsKey('nom')) {
            // Format : [{ "id": 1, "nom": "..." }]
            return data.map((e) => e['nom'].toString()).toList();
          } else {
            // Format : ["..."]
            return data.map((e) => e.toString()).toList();
          }
        } else {
          throw Exception("Format de données inattendu : $data");
        }
      } else {
        throw Exception(
          'Erreur lors de la récupération des catégories : ${response.statusCode}',
        );
      }
    } catch (e) {
      print("Erreur getCategories : $e");
      throw Exception('Erreur lors de la récupération des catégories : $e');
    }
  }

  Future<List<Produit>> getProduitsParCategorie(String categorie) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/produits/categorie/$categorie'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.map((json) => Produit.fromJson(json)).toList();
      } else {
        throw Exception('Erreur serveur : ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Erreur : $e');
    }
  }
}
