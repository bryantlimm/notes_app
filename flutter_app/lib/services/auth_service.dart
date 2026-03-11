import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decoder/jwt_decoder.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  // ── Change this to your local machine IP if running on a real device ─────
  // static const String _baseUrl = 'http://10.0.2.2:3000';
  static const String _baseUrl = 'http://localhost:3000';
  // static const String _baseUrl = 'http://192.168.x.x:3000'; // Real device

  static const String _tokenKey = 'jwt_token';

  // ─── Login ────────────────────────────────────────────────────────────────
  /// Returns null on success, or an error message string on failure.
  Future<String?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$_baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        await _saveToken(data['token']);
        return null; // success
      } else {
        final data = jsonDecode(response.body);
        return data['error'] ?? 'Login failed';
      }
    } catch (e) {
      return 'Network error: $e';
    }
  }

  // ─── Token helpers ────────────────────────────────────────────────────────
  Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<bool> hasValidToken() async {
    final token = await getToken();
    if (token == null) return false;
    return !JwtDecoder.isExpired(token);
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
  }
}
