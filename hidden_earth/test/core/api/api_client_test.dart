import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import 'package:hidden_earth/core/api/api_client.dart';
import 'package:hidden_earth/core/api/api_exception.dart';

import '../../helpers/fake_secure_store.dart';

void main() {
  group('ApiClient', () {
    test('GET decodes JSON', () async {
      final client = MockClient((request) async {
        expect(request.url.scheme, 'https');

        return http.Response('{"ok":true}', 200);
      });

      final api = ApiClient(
        client,
        host: 'api.opentripmap.com',
        secureStore: FakeSecureStore(),
      );

      final result = await api.get('/test');

      expect((result as Map<String, dynamic>)['ok'], isTrue);

      client.close();
    });

    test('maps 401 to UnauthorizedException', () async {
      final client = MockClient((request) async => http.Response('', 401));

      final api = ApiClient(
        client,
        host: 'api.opentripmap.com',
        secureStore: FakeSecureStore(),
      );

      await expectLater(
        api.get('/test'),
        throwsA(isA<UnauthorizedException>()),
      );

      client.close();
    });

    test('maps 404 to NotFoundException', () async {
      final client = MockClient((request) async => http.Response('', 404));

      final api = ApiClient(
        client,
        host: 'api.opentripmap.com',
        secureStore: FakeSecureStore(),
      );

      await expectLater(api.get('/test'), throwsA(isA<NotFoundException>()));

      client.close();
    });

    test('maps 503 to ServerException', () async {
      final client = MockClient((request) async => http.Response('', 503));

      final api = ApiClient(
        client,
        host: 'api.opentripmap.com',
        secureStore: FakeSecureStore(),
      );

      await expectLater(api.get('/test'), throwsA(isA<ServerException>()));

      client.close();
    });

    test('maps malformed JSON to BadResponseException', () async {
      final client = MockClient((request) async => http.Response('{oops', 200));

      final api = ApiClient(
        client,
        host: 'api.opentripmap.com',
        secureStore: FakeSecureStore(),
      );

      await expectLater(api.get('/test'), throwsA(isA<BadResponseException>()));

      client.close();
    });

    test('maps SocketException to NoConnectionException', () async {
      final client = MockClient((request) async {
        throw const SocketException('No connection');
      });

      final api = ApiClient(
        client,
        host: 'api.opentripmap.com',
        secureStore: FakeSecureStore(),
      );

      await expectLater(
        api.get('/test'),
        throwsA(isA<NoConnectionException>()),
      );

      client.close();
    });
  });
}
