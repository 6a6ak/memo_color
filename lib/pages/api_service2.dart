import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  final String baseUrl = 'https://color.tricks.se/app';

  Future<bool> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login_api.php'),
      body: {'username': username, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['status'] == 'success';
    }
    return false;
  }

  Future<bool> register(String username, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/register_api.php'),
      body: {'username': username, 'email': email, 'password': password},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['status'] == 'success';
    }
    return false;
  }

  Future<List<Map<String, dynamic>>> getAllPalettes() async {
    final response = await http.get(Uri.parse('$baseUrl/get_palettes_api.php'));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      }
    }
    return [];
  }

  Future<List<Map<String, dynamic>>> getUserPalettes({required String? token}) async {
    if (token == null) {
      throw Exception('Token is required to fetch user palettes.');
    }
    final response = await http.get(
      Uri.parse('$baseUrl/get_user_palettes_api.php'),
      headers: {'Authorization': token},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data['status'] == 'success') {
        return List<Map<String, dynamic>>.from(data['data'] ?? []);
      }
    }
    return [];
  }
}
