import 'dart:convert';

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
    if (id == null) return _baseUrl;
    return Uri.parse('${_baseUrl.toString()}/${Uri.encodeComponent(id)}');
  }

  Future<http.Response> _send(Future<http.Response> Function() request) async {
    late final http.Response response;

    try {
      response = await request();
    } on http.ClientException {
      throw const NoConnectionException();
    }

    if (response.statusCode == 401) {
      throw const UnauthorizedException();
    }

    if (response.statusCode == 404) {
      throw const NotFoundException();
    }

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw BadResponseException(
        'MockAPI returned HTTP ${response.statusCode}',
      );
    }

    return response;
  }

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
    }
  }

  @override
  Future<List<SavedPlace>> getAll() async {
    final response = await _send(() => _client.get(_url()));

    final data = _decode(response);

    if (data is! List) {
      throw const BadResponseException('Expected a list of saved places');
    }

    return data.map(_parsePlace).toList();
  }

  @override
  Future<SavedPlace> getById(String id) async {
    final response = await _send(() => _client.get(_url(id)));

    return _parsePlace(_decode(response));
  }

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

  @override
  Future<void> deleteById(String id) async {
    await _send(() => _client.delete(_url(id)));
  }
}
