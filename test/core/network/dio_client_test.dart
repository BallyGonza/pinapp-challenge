import 'package:flutter_test/flutter_test.dart';
import 'package:pinapp_challenge/core/network/dio_client.dart';

void main() {
  group('DioClient.create', () {
    test('uses the default base URL and timeouts when unset', () {
      final dio = DioClient.create();

      expect(dio.options.baseUrl, DioClient.defaultBaseUrl);
      expect(dio.options.connectTimeout, const Duration(seconds: 10));
      expect(dio.options.receiveTimeout, const Duration(seconds: 10));
      expect(dio.options.headers['Content-Type'], 'application/json');
      expect(dio.options.headers['Accept'], 'application/json');
    });

    test('accepts overrides for base URL and timeouts', () {
      final dio = DioClient.create(
        baseUrl: 'https://example.com',
        connectTimeout: const Duration(seconds: 5),
        receiveTimeout: const Duration(seconds: 5),
      );

      expect(dio.options.baseUrl, 'https://example.com');
      expect(dio.options.connectTimeout, const Duration(seconds: 5));
      expect(dio.options.receiveTimeout, const Duration(seconds: 5));
    });
  });
}
