import 'api_exception.dart';

String apiErrorMessage(Object error) {
  if (error is ApiException) {
    return switch (error) {
      UnauthorizedException() => 'Session expired. Please sign in again.',

      NotFoundException() =>
        'This place is no longer available. Go back '
            'and select another place.',

      ServerException(statusCode: final code) =>
        'Server error ($code). Please try again.',

      NoConnectionException() =>
        'No internet connection. Check your connection '
            'and try again.',

      BadResponseException() =>
        'Could not read the server response. '
            'Please try again.',

      ClientException(statusCode: final code) =>
        'Request failed (HTTP $code). '
            'Please check your request.',
    };
  }

  return 'Something went wrong. Please try again.';
}
