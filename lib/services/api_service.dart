import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/post.dart';

class ApiService {
  ApiService({http.Client? client})
      : _client = client ?? http.Client(),
        _ownsClient = client == null;

  final http.Client _client;
  final bool _ownsClient;

  static final Uri _postsUri = Uri.https(
    'jsonplaceholder.typicode.com',
    '/posts',
  );

  Future<List<Post>> fetchPosts() async {
    final response = await _client
        .get(
          _postsUri,
          headers: const {
            'Accept': 'application/json',
            'User-Agent': 'takeweb_demo/1.0',
          },
        )
        .timeout(const Duration(seconds: 15));

    if (response.statusCode != 200) {
      throw ApiException(
        'Failed to load posts. Status code: ${response.statusCode}. '
        'Response: ${response.body}',
      );
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! List) {
      throw const ApiException('Unexpected response format from server.');
    }

    return decoded
        .whereType<Map<String, dynamic>>()
        .map(Post.fromJson)
        .toList(growable: false);
  }

  void dispose() {
    if (_ownsClient) {
      _client.close();
    }
  }
}

class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}
