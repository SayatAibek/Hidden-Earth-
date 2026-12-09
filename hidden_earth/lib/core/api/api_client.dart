import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient(this._client, {required this.host, required this._secureStore});

  final http.Client _client;
  final String host;
  final SecureStore _secureStore;

  static const timeout = Duration(seconds: 10);

  Future<dynamic> get(
    String path, {
    Map<String, String>? query,
    bool authenticated = false,
  }) {
    return _send('GET', path, query: query, authenticated: authenticated);
  }

  Future<dynamic> post(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) {
    return _send('POST', path, body: body, authenticated: authenticated);
  }

  Future<dynamic> put(
    String path,
    Map<String, dynamic> body, {
    bool authenticated = false,
  }) {
    return _send('PUT', path, body: body, authenticated: authenticated);
  }

  Future<dynamic> delete(String path, {bool authenticated = false}) {
    return _send('DELETE', path, authenticated: authenticated);
  }

  Future<dynamic> _send(
    String method,
    String path, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
    bool authenticated = false,
  }) async {
    final uri = Uri.https(host, path, query);
    final stopwatch = Stopwatch()..start();
    int? statusCode;

    try {
      final headers = <String, String>{
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        'User-Agent': 'HiddenEarthStudentApp/0.1',
      };

      if (authenticated) {
        final token = await _secureStore.readToken();

        if (token == null || token.isEmpty) {
          throw const UnauthorizedException();
        }

        headers['Authorization'] = 'Bearer $token';
      }

      final request = http.Request(method, uri);
      request.headers.addAll(headers);

      if (body != null) {
        request.body = jsonEncode(body);
      }

      final streamedResponse = await _client.send(request).timeout(timeout);

      final response = await http.Response.fromStream(streamedResponse)
          .timeout(timeout);

      statusCode = response.statusCode;

      _check(response);

      if (response.body.isEmpty) {
        return null;
      }

      return _decode(response.body);
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    } finally {
      stopwatch.stop();

      if (kDebugMode) {
        developer.log(
          '$method ${uri.path} '
          '${statusCode ?? "network error"} '
          '${stopwatch.elapsedMilliseconds}ms',
          name: 'api',
        );
      }
    }
  }

  void _check(http.Response response) {
    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      return;
    }

    if (status == 401) {
      throw const UnauthorizedException();
    }

    if (status == 404) {
      throw const NotFoundException();
    }

    if (status >= 500) {
      throw ServerException(status);
    }

    if (status >= 400) {
      throw ClientException(status);
    }

    throw BadResponseException('Unexpected HTTP status: $status');
  }

  dynamic _decode(String body) {
    try {
      return jsonDecode(body);
    } on FormatException {
      throw const BadResponseException('Server returned invalid JSON');
    }
  }
}
