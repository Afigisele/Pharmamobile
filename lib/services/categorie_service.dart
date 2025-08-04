import 'dart:convert';
import 'package:http/http.dart' as http;

class CategorieService {
  final String baseUrl = 'http://10.150.15.18:8080/api/categories';

  Future<List<String>> getCategories() async {
    try {
      final response = await http.get(Uri.parse(baseUrl));

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        print("Catégories reçues : $data");

        return data.map((cat) => cat['nom'].toString()).toList();
      } else {
        print("Erreur serveur : ${response.statusCode}");
        throw Exception('Échec lors de la récupération des catégories');
      }
    } catch (e) {
      throw Exception('Erreur de connexion : $e');
    }
  }
}
