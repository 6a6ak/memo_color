import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

const String baseUrl = 'https://color.tricks.se/app'; // Base URL for API

class ApiService {
  // Login method to authenticate user and store token
  Future<void> login(String username, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login_api.php'),
        body: {'username': username, 'password': password},
      );

      // Log response for debugging
      print('Login Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'success' && data.containsKey('token')) {
          SharedPreferences prefs = await SharedPreferences.getInstance();
          await prefs.setString('token', data['token']); // Store token
          print('Token saved: ${data['token']}');
        } else {
          throw Exception(data['message'] ?? 'Login failed.');
        }
      } else {
        throw Exception('Failed to login. Server returned ${response.statusCode}');
      }
    } catch (e) {
      // Handle unexpected errors
      print('Login Error: $e');
      rethrow;
    }
  }

  // Fetch user palettes using stored token
  Future<List<Map<String, dynamic>>> fetchUserPalettes() async {
    try {
      SharedPreferences prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) {
        throw Exception('Token not found. Please log in again.');
      }

      final response = await http.get(
        Uri.parse('$baseUrl/get_palettes_api.php'),
        headers: {'Authorization': token}, // Add token to headers
      );

      // Log response for debugging
      print('Fetch Palettes Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        if (data['status'] == 'success' && data['data'] is List) {
          return List<Map<String, dynamic>>.from(data['data']);
        } else {
          throw Exception(data['message'] ?? 'Failed to fetch palettes.');
        }
      } else {
        throw Exception('Failed to fetch palettes. Server returned ${response.statusCode}');
      }
    } catch (e) {
      // Handle unexpected errors
      print('Fetch Palettes Error: $e');
      rethrow;
    }
  }
}
