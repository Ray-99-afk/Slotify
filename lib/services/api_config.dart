///
/// Central API configuration and HTTP helper for the Slotify Flutter app.
///
/// All service files use this class to communicate with the Python FastAPI backend.
///
/// Change [baseUrl] when testing on a physical device or deploying:
///   - iOS Simulator  → http://localhost:8000
///   - Android Emulator → http://10.0.2.2:8000
///   - Physical device  → http://<your-computer-ip>:8000
///

import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiConfig {
  // ── Base URL of the Python FastAPI server ──
  static const String baseUrl = 'http://localhost:8000';

  // ── JWT token stored in memory after login ──
  static String? _token;

  static void setToken(String? token) {
    _token = token;
  }

  static String? get token => _token;

  /// Standard headers sent with every request.
  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        if (_token != null) 'Authorization': 'Bearer $_token',
      };

  // ═══════════════════════════════════════════════════════════════
  //  HTTP Helper Methods
  // ═══════════════════════════════════════════════════════════════

  /// GET request → returns a single JSON object.
  static Future<Map<String, dynamic>> get(String path) async {
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: headers,
    );
    return _handleResponse(response);
  }

  /// GET request → returns a JSON list.
  static Future<List<dynamic>> getList(String path) async {
    final response = await http.get(
      Uri.parse('$baseUrl$path'),
      headers: headers,
    );
    if (response.statusCode >= 400) {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Request failed');
    }
    return jsonDecode(response.body) as List<dynamic>;
  }

  /// POST request → sends JSON body, returns a JSON object.
  static Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  /// PUT request → sends JSON body, returns a JSON object.
  static Future<Map<String, dynamic>> put(
    String path,
    Map<String, dynamic> body,
  ) async {
    final response = await http.put(
      Uri.parse('$baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _handleResponse(response);
  }

  /// DELETE request → returns nothing on success.
  static Future<void> delete(String path) async {
    final response = await http.delete(
      Uri.parse('$baseUrl$path'),
      headers: headers,
    );
    if (response.statusCode >= 400) {
      final error = jsonDecode(response.body);
      throw Exception(error['detail'] ?? 'Request failed');
    }
  }

  /// Parse the response — throw on error, return JSON on success.
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final body = jsonDecode(response.body);
    if (response.statusCode >= 400) {
      throw Exception(body['detail'] ?? 'Request failed');
    }
    return body as Map<String, dynamic>;
  }
}
