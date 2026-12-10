import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../core/api/api_exception.dart';
import '../models/saved_place.dart';
import 'saved_place_repository.dart';

class HttpSavedPlaceRepository implements SavedPlaceRepository {
  HttpSavedPlaceRepository(this._client);

  final http.Client _client;

  static final Uri _baseUrl = Uri.parse(
    'https://6b18004c130972d84bdce4e8.mockapi.io'
    '/api/v1/saved_places',
  );

  Uri _url([String? id]) {
    if (id == null) {
      return _baseUrl;
    }

    return Uri.parse('${_baseUrl.toString()}/${Uri.encodeComponent(id)}');
  }

  // HTTP REQUEST AND ERROR HANDLING

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    late final http.Response response;

    try {
      response = await request().timeout(const Duration(seconds: 10));
    } on TimeoutException {
      throw const NoConnectionException();
    } on SocketException {
      throw const NoConnectionException();
    } on http.ClientException {
      throw const NoConnectionException();
    }

    final status = response.statusCode;

    if (status >= 200 && status < 300) {
      return response;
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

    throw BadResponseException('Unexpected MockAPI status: $status');
  }

  // JSON PARSING

  dynamic _decode(http.Response response) {
    try {
      return jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      throw const BadResponseException('MockAPI returned invalid JSON');
    }
  }

  SavedPlace _parsePlace(dynamic value) {
    if (value is! Map<String, dynamic>) {
      throw const BadResponseException('Expected a saved place object');
    }

    try {
      return SavedPlace.fromJson(value);
    } on TypeError {
      throw const BadResponseException('Invalid saved place fields');
    } on FormatException {
      throw const BadResponseException('Invalid saved place format');
    }
  }

  // GET ALL

  @override
  Future<List<SavedPlace>> getAll() async {
    final response = await _send(() => _client.get(_url()));

    final data = _decode(response);

    if (data is! List) {
      throw const BadResponseException('Expected a list of saved places');
    }

    return data.map(_parsePlace).toList();
  }

  // GET BY ID

  @override
  Future<SavedPlace> getById(String id) async {
    final response = await _send(() => _client.get(_url(id)));

    return _parsePlace(_decode(response));
  }

  // CREATE

  @override
  Future<SavedPlace> create(SavedPlace place) async {
    final response = await _send(
      () => _client.post(
        _url(),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(place.toRequestJson()),
      ),
    );

    return _parsePlace(_decode(response));
  }

  // UPDATE

  @override
  Future<SavedPlace> update(SavedPlace place) async {
    final id = place.id;

    if (id == null || id.isEmpty) {
      throw const BadResponseException('Saved place ID is required for update');
    }

    final response = await _send(
      () => _client.put(
        _url(id),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(place.toRequestJson()),
      ),
    );

    return _parsePlace(_decode(response));
  }

  // DELETE

  @override
  Future<void> deleteById(String id) async {
    await _send(() => _client.delete(_url(id)));
  }
}
