import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String baseUrl = 'http://10.20.0.29:8080/auth';

  static Future<Map<String, dynamic>> login(
    String email,
    String motDePasse,
    dynamic emailController,
    dynamic motDePasseController,
  ) async {
    final response = await http.post(
      Uri.parse(
        "http://10.0.2.2:8080/auth/login",
      ), // ou 192.168.x.x si sur mobile réel
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "email": emailController.text,
        "motDePasse": motDePasseController.text,
      }),
    );
    if (response.statusCode == 200) {
      return {'success': true, 'data': jsonDecode(response.body)};
    } else {
      return {
        'success': false,
        'message':
            response.body.isNotEmpty
                ? response.body
                : 'Erreur inconnue lors de la connexion',
      };
    }
  }
}
