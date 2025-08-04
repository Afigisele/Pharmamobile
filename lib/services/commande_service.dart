import 'dart:convert';
import 'package:http/http.dart' as http;

class CommandeService {
  final String baseUrl = "http://10.150.15.18:8080/api/commandes";

  // Envoie une commande à l’API
  Future<void> passerCommande({
    required String utilisateurId,
    required List panier,
  }) async {
    final produits =
        panier
            .map(
              (item) => {
                "produitId": item.produit.id,
                "quantite": item.quantite,
              },
            )
            .toList();

    final body = jsonEncode({
      "utilisateurId": int.parse(utilisateurId), // on force en int
      "items":
          panier
              .map(
                (item) => {
                  "produitId": item.produit.id,
                  "quantite": item.quantite,
                },
              )
              .toList(),
    });

    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: body,
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception("Erreur lors de la commande : ${response.body}");
    }
  }

  // Cette méthode permet de récupérer les commandes pour un utilisateur
  Future<List<Map<String, dynamic>>> getCommandes(int utilisateurId) async {
    final url = "$baseUrl/utilisateur/$utilisateurId";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception("Erreur de chargement des commandes : ${response.body}");
    }
  }
}
