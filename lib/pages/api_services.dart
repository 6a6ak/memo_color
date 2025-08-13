import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'constants.dart'; // Contains API URLs like loginApiUrl, registerApiUrl, getUserPalettesApiUrl

class ApiService {
  static final ApiService _instance = ApiService._internal();
  String? _token;

  factory ApiService() {
    return _instance;
  }

  ApiService._internal();

  // Save token securely
  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', token);
    _token = token;
  }

  // Load token from storage
  Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
  }

  Future<void> login(String username, String password) async {
    final url = Uri.parse(loginApiUrl);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'username': username, 'password': password},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          await saveToken(responseData['token']);
        } else {
          throw Exception(responseData['message'] ?? 'Login failed');
        }
      } else {
        throw Exception('Failed to login. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error during login: $e');
    }
  }

  Future<void> register(String username, String email, String password) async {
    final url = Uri.parse(registerApiUrl);
    try {
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'username': username, 'email': email, 'password': password},
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] != 'success') {
          throw Exception(responseData['message'] ?? 'Registration failed');
        }
      } else {
        throw Exception('Failed to register. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error during registration: $e');
    }
  }

  Future<List<Map<String, dynamic>>> getUserPalettes() async {
    if (_token == null) {
      await loadToken();
      if (_token == null) {
        throw Exception('Token is not set or found. Please log in again.');
      }
    }

    final url = Uri.parse(getUserPalettesApiUrl);
    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_token',
        },
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        if (responseData['status'] == 'success') {
          return List<Map<String, dynamic>>.from(responseData['data']);
        } else {
          throw Exception(responseData['message'] ?? 'Failed to load user palettes');
        }
      } else {
        throw Exception('Failed to load user palettes. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error fetching user palettes: $e');
    }
  }

  // Helper to print token for debugging
  Future<String?> debugPrintToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');
    print('DEBUG: Token in SharedPreferences: ${token ?? 'null'}');
    return token;
  }

  Future<bool> addUserPalette(String packName, List<String> colors) async {
    // Print token for debugging
    await debugPrintToken();
    if (_token == null) {
      await loadToken();
      if (_token == null) {
        throw Exception('Token is not set or found. Please log in again.');
      }
    }
    print('DEBUG: Using token for addUserPalette: ${_token ?? 'null'}');
    final url = Uri.parse(addPaletteApiUrl);
    final Map<String, String> body = {
      'pack_name': packName,
    };
    for (int i = 0; i < 10; i++) {
      body['color${i + 1}'] = i < colors.length ? colors[i] : '';
    }
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Authorization': 'Bearer ${_token ?? ''}',
        },
        body: body,
      );
      print('DEBUG: addUserPalette response: ${response.body}');
      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return responseData['status'] == 'success';
      } else {
        throw Exception('Failed to add palette. Status code: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error adding palette: $e');
    }
  }

  // Logout and clear token
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
    _token = null;
  }
}
