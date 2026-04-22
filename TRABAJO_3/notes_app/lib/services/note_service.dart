// services/note_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/note.dart';

class NoteService {
  final String _url = 'https://jsonplaceholder.typicode.com/posts?_limit=10';

  Future<List<Note>> fetchNotes() async {
    final response = await http.get(Uri.parse(_url));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((json) => Note.fromJson(json)).toList();
    } else {
      throw Exception('No se pudieron cargar las notas');
    }
  }
}
