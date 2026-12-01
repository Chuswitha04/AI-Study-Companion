
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/note.dart';

class ApiService {
  // Android Emulator: use 10.0.2.2 to reach the PC's localhost.
  // For a physical phone, replace this with your computer's LAN IP.
  static const String baseUrl = 'http://10.0.2.2:8000';

  static const Duration timeout = Duration(seconds: 15);

  static Future<List<Note>> getNotes() async {
    final response = await http
        .get(Uri.parse('$baseUrl/notes'))
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch notes (${response.statusCode})');
    }

    final decoded = jsonDecode(response.body);

    if (decoded is! List) {
      throw Exception('Invalid notes response from server.');
    }

    return decoded
        .map((item) => Note.fromMap(
              Map<String, dynamic>.from(item as Map),
            ))
        .toList();
  }

  static Future<void> createNote(Note note) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/notes'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'title': note.title,
            'subject': note.subject,
            'content': note.content,
            'createdAt': note.createdAt,
          }),
        )
        .timeout(timeout);

    if (response.statusCode != 201) {
      throw Exception('Failed to save note (${response.statusCode})');
    }
  }

  static Future<void> updateNote(Note note) async {
    if (note.id == null) {
      throw Exception('Note ID is missing.');
    }

    final response = await http
        .put(
          Uri.parse('$baseUrl/notes/${note.id}'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'title': note.title,
            'subject': note.subject,
            'content': note.content,
            'createdAt': note.createdAt,
          }),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to update note (${response.statusCode})');
    }
  }

  static Future<void> deleteNote(int id) async {
    final response = await http
        .delete(Uri.parse('$baseUrl/notes/$id'))
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw Exception('Failed to delete note (${response.statusCode})');
    }
  }
}
