sealed class AppException implements Exception {
  const AppException(this.message, {this.statusCode, this.cause});

  final String message;
  final int? statusCode;
  final Object? cause;

  @override
  String toString() =>
      '$runtimeType(statusCode: $statusCode, message: $message)';
}

final class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Please check your network.',
  ]);
}

final class TimeoutException extends AppException {
  const TimeoutException([
    super.message = 'The request timed out. Please try again.',
  ]);
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([
    super.message = 'Your session has expired. Please sign in again.',
  ]) : super(statusCode: 401);
}

final class ServerException extends AppException {
  const ServerException(super.message, {super.statusCode, super.cause});
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {super.statusCode = 400});
}

final class CacheException extends AppException {
  const CacheException(super.message, {super.cause});
}

final class RequestCancelledException extends AppException {
  const RequestCancelledException([super.message = 'Request was cancelled.']);
}

final class UnknownException extends AppException {
  const UnknownException([
    super.message = 'Something went wrong. Please try again.',
    Object? cause,
  ]) : super(cause: cause);
}
