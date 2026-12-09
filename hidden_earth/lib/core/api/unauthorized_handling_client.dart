import 'package:http/http.dart' as http;

class UnauthorizedHandlingClient extends http.BaseClient {
  UnauthorizedHandlingClient(this._inner, {required this.onUnauthorized});

  final http.Client _inner;
  final Future<void> Function() onUnauthorized;

  bool _handlingUnauthorized = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final response = await _inner.send(request);

    if (response.statusCode == 401 && !_handlingUnauthorized) {
      _handlingUnauthorized = true;

      try {
        await onUnauthorized();
      } finally {
        _handlingUnauthorized = false;
      }
    }

    return response;
  }

  @override
  void close() {
    _inner.close();
  }
}
