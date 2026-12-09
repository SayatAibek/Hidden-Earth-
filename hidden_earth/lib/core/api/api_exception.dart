sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

final class NoConnectionException extends ApiException {
  const NoConnectionException([
    super.message = 'No internet connection or request timed out',
  ]);
}

final class UnauthorizedException extends ApiException {
  const UnauthorizedException([
    super.message = 'Unauthorized. Please sign in again.',
  ]);
}

final class NotFoundException extends ApiException {
  const NotFoundException([
    super.message = 'The requested resource was not found.',
  ]);
}

final class ClientException extends ApiException {
  const ClientException(this.statusCode, [String? message])
    : super(message ?? 'Client error: $statusCode');

  final int statusCode;
}

final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('Server error: $statusCode');

  final int statusCode;
}

final class BadResponseException extends ApiException {
  const BadResponseException([super.message = 'Invalid server response']);
}
