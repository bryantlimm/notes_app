import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';
import '../../../../models/note.dart';

class NotesService {
  NotesService._();
  static final NotesService instance = NotesService._();

  static const String _baseUrl = 'http://localhost:3000';

  // ─── Shared header builder ────────────────────────────────────────────────
  Future<Map<String, String>> _authHeaders() async {
    final token = await AuthService.instance.getToken();
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // ─── GET /notes ───────────────────────────────────────────────────────────
  Future<List<Note>> getNotes() async {
    final isValid = await AuthService.instance.hasValidToken();
    if (!isValid) throw Exception('Token invalid or expired. Please log in again.');

    final response = await http.get(
      Uri.parse('$_baseUrl/notes'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final List list = data['notes'];
      return list.map((e) => Note.fromJson(e)).toList();
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Unauthorized. Please log in again.');
    } else {
      throw Exception('Failed to fetch notes');
    }
  }

  // ─── POST /notes ──────────────────────────────────────────────────────────
  Future<Note> addNote(String title, String body) async {
    final isValid = await AuthService.instance.hasValidToken();
    if (!isValid) throw Exception('Token invalid or expired. Please log in again.');

    final response = await http.post(
      Uri.parse('$_baseUrl/notes'),
      headers: await _authHeaders(),
      body: jsonEncode({'title': title, 'body': body}),
    );

    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      return Note(
        id: data['id'],
        title: data['title'],
        body: body,
        createdAt: DateTime.now().toIso8601String(),
      );
    } else if (response.statusCode == 401 || response.statusCode == 403) {
      throw Exception('Unauthorized. Please log in again.');
    } else {
      final data = jsonDecode(response.body);
      throw Exception(data['error'] ?? 'Failed to add note');
    }
  }
}
