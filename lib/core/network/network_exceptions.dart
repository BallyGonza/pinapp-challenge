/// Thrown when a network request fails due to connectivity or timeout.
final class NetworkException implements Exception {
  /// Creates a [NetworkException] with an optional [message].
  const NetworkException([this.message = 'Network connection failed']);

  /// Human-readable error description.
  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// Thrown when the server returns an error response (4xx / 5xx).
final class ServerException implements Exception {
  /// Creates a [ServerException] with an optional [statusCode] and [message].
  const ServerException({
    this.statusCode,
    this.message = 'Server error',
  });

  /// HTTP status code when available.
  final int? statusCode;

  /// Human-readable error description.
  final String message;

  @override
  String toString() => 'ServerException($statusCode): $message';
}

/// Thrown when response data cannot be parsed into the expected model.
final class ParseException implements Exception {
  /// Creates a [ParseException] with an optional [message].
  const ParseException([this.message = 'Failed to parse response']);

  /// Human-readable error description.
  final String message;

  @override
  String toString() => 'ParseException: $message';
}
