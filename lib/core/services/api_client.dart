import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

/// Shared HTTP gateway used by Flutter to communicate with the REST API.
class ApiClient {
  ApiClient._({http.Client? httpClient})
    : _httpClient = httpClient ?? http.Client();

  static final ApiClient instance = ApiClient._();

  final http.Client _httpClient;

  String baseUrl = _defaultBaseUrl;

  static String get _defaultBaseUrl {
    if (kIsWeb) {
      return 'http://127.0.0.1:3000/api';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:3000/api';
    }

    return 'http://127.0.0.1:3000/api';
  }

  Future<Map<String, dynamic>> getJson(String endpoint) {
    return _sendJson(method: 'GET', endpoint: endpoint);
  }

  Future<Map<String, dynamic>> postJson(
    String endpoint, {
    required Map<String, dynamic> body,
  }) {
    return _sendJson(method: 'POST', endpoint: endpoint, body: body);
  }

  Future<Map<String, dynamic>> deleteJson(String endpoint) {
    return _sendJson(method: 'DELETE', endpoint: endpoint);
  }

  Future<Map<String, dynamic>> _sendJson({
    required String method,
    required String endpoint,
    Map<String, dynamic>? body,
  }) async {
    final normalisedEndpoint = endpoint.startsWith('/')
        ? endpoint
        : '/$endpoint';
    final uri = Uri.parse('$baseUrl$normalisedEndpoint');

    try {
      late final http.Response response;

      switch (method) {
        case 'GET':
          response = await _httpClient
              .get(uri, headers: _headers)
              .timeout(const Duration(seconds: 12));
          break;
        case 'POST':
          response = await _httpClient
              .post(
                uri,
                headers: _headers,
                body: jsonEncode(body ?? const <String, dynamic>{}),
              )
              .timeout(const Duration(seconds: 12));
          break;
        case 'DELETE':
          response = await _httpClient
              .delete(uri, headers: _headers)
              .timeout(const Duration(seconds: 12));
          break;
        default:
          throw UnsupportedError('Unsupported HTTP method: $method');
      }

      final decoded = _decodeBody(response.body);

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          _extractMessage(decoded) ??
              'The request failed with status ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }

      return decoded;
    } on TimeoutException {
      throw const ApiException(
        'The server took too long to respond. Check that the API is running.',
      );
    } on ApiException {
      rethrow;
    } catch (error, stackTrace) {
      debugPrint('MyBooks API connection error: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const ApiException(
        'Cannot connect to the MyBooks API. Start the backend server and try again.',
      );
    }
  }

  Map<String, dynamic> _decodeBody(String body) {
    if (body.trim().isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('The server returned an unexpected response.');
    }

    return decoded;
  }

  String? _extractMessage(Map<String, dynamic> json) {
    final value = json['message'] ?? json['error'];
    final text = value?.toString().trim();
    return text == null || text.isEmpty ? null : text;
  }

  Map<String, String> get _headers => const <String, String>{
    'Accept': 'application/json',
    'Content-Type': 'application/json; charset=UTF-8',
  };
}
