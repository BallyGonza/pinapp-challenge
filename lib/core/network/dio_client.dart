import 'package:dio/dio.dart';

/// Factory for the shared [Dio] HTTP client.
///
/// A single instance must be created at app startup and injected into
/// datasources. Never instantiate [Dio] per network call.
abstract final class DioClient {
  /// JSONPlaceholder base URL for the challenge API.
  static const String defaultBaseUrl =
      'https://jsonplaceholder.typicode.com';

  /// Creates a configured [Dio] instance ready for injection.
  static Dio create({
    String baseUrl = defaultBaseUrl,
    Duration connectTimeout = const Duration(seconds: 10),
    Duration receiveTimeout = const Duration(seconds: 10),
  }) {
    return Dio(
      BaseOptions(
        baseUrl: baseUrl,
        connectTimeout: connectTimeout,
        receiveTimeout: receiveTimeout,
        headers: const {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      ),
    );
  }
}
