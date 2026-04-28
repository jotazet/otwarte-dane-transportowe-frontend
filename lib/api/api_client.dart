import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    String? baseUrl,
  })  : _httpClient = httpClient ?? http.Client(),
        _baseUrl = baseUrl ?? _defaultBaseUrl;

  static const _defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://localhost:8000',
  );

  static final instance = ApiClient();

  final http.Client _httpClient;
  final String _baseUrl;

  Future<List<Map<String, dynamic>>> fetchBlogPosts() {
    return _getList('/api/blog/posts/');
  }

  Future<Map<String, dynamic>> fetchBlogPost(int id) {
    return _getMap('/api/blog/posts/$id/');
  }

  Future<void> reactToPost(int postId, String? reaction) async {
    final response = await _httpClient.post(
      _uri('/api/blog/reactions/$postId/'),
      headers: const {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({'reaction': reaction}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }
  }

  Future<List<Map<String, dynamic>>> fetchTransportOrganizations() {
    return _getList('/api/cases/transport-organizations/');
  }

  Future<Map<String, dynamic>> fetchTransportOrganization(int id) {
    return _getMap('/api/cases/transport-organizations/$id/');
  }

  Future<List<Map<String, dynamic>>> fetchDataProviders() {
    return _getList('/api/cases/data-providers/');
  }

  Future<List<Map<String, dynamic>>> fetchCaseStatuses() {
    return _getList('/api/cases/case-statuses/');
  }

  Future<List<Map<String, dynamic>>> fetchFeedCatalog() {
    return _getList('/api/data_manager/feeds/');
  }

  Future<Map<String, dynamic>> fetchFeedCatalogOrganization(int id) {
    return _getMap('/api/data_manager/feeds/$id/');
  }

  Future<Map<String, dynamic>> _getMap(String path) async {
    final decoded = await _getJson(path);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    throw const FormatException('Unexpected API response shape');
  }

  Future<List<Map<String, dynamic>>> _getList(String path) async {
    final decoded = await _getJson(path);
    final items = switch (decoded) {
      final List<dynamic> list => list,
      final Map<String, dynamic> map when map['results'] is List => map['results'] as List<dynamic>,
      _ => throw const FormatException('Unexpected API response shape'),
    };

    return items
        .whereType<Map>()
        .map((item) => item.cast<String, dynamic>())
        .toList(growable: false);
  }

  Future<Object?> _getJson(String path) async {
    final response = await _httpClient.get(
      _uri(path),
      headers: const {'Accept': 'application/json'},
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw ApiException(response.statusCode, response.body);
    }

    return jsonDecode(utf8.decode(response.bodyBytes));
  }

  Uri _uri(String path) {
    final normalizedBase = _baseUrl.endsWith('/')
        ? _baseUrl.substring(0, _baseUrl.length - 1)
        : _baseUrl;
    return Uri.parse('$normalizedBase$path');
  }
}

class ApiException implements Exception {
  const ApiException(this.statusCode, this.body);

  final int statusCode;
  final String body;

  @override
  String toString() => 'API request failed with HTTP $statusCode';
}
