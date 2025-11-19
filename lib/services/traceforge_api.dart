import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/repo_document.dart';

class TraceForgeApi {
  TraceForgeApi({http.Client? client, String? baseUrl})
    : _client = client ?? http.Client(),
      _baseUrl =
          baseUrl ??
          const String.fromEnvironment(
            'TRACEFORGE_API_BASE_URL',
            defaultValue: 'http://localhost:8080',
          );

  final http.Client _client;
  final String _baseUrl;

  String get baseUrl => _baseUrl;

  Future<List<RepoDocument>> fetchAvailableDocs() async {
    final uri = Uri.parse('$_baseUrl/getList');
    final response = await _client.get(uri);

    if (response.statusCode != 200) {
      throw Exception('Failed to load documentation list');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;
    return RepoDocument.fromJsonList(data);
  }

  Future<String> fetchDocumentationBody(int id) async {
    final uri = Uri.parse('$_baseUrl/getMarkDown');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json', 'identity': id.toString()},
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch documentation');
    }

    return response.body;
  }

  Future<String> generateDocumentation(String repoPath) async {
    final uri = Uri.parse('$_baseUrl/generateMarkDown/');
    final response = await _client.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'path': repoPath}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to generate documentation');
    }

    return response.body;
  }

  void dispose() => _client.close();
}
