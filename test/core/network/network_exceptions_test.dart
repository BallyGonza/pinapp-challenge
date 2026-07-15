import 'package:flutter_test/flutter_test.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';

void main() {
  group('NetworkException', () {
    test('uses default message and formats toString', () {
      const exception = NetworkException();

      expect(exception.message, 'Network connection failed');
      expect(
        exception.toString(),
        'NetworkException: Network connection failed',
      );
    });

    test('accepts a custom message', () {
      const exception = NetworkException('Offline');

      expect(exception.toString(), 'NetworkException: Offline');
    });
  });

  group('ServerException', () {
    test('uses default message and formats toString', () {
      const exception = ServerException();

      expect(exception.statusCode, isNull);
      expect(exception.toString(), 'ServerException(null): Server error');
    });

    test('includes the status code when provided', () {
      const exception = ServerException(statusCode: 500, message: 'Down');

      expect(exception.toString(), 'ServerException(500): Down');
    });
  });

  group('ParseException', () {
    test('uses default message and formats toString', () {
      const exception = ParseException();

      expect(exception.toString(), 'ParseException: Failed to parse response');
    });

    test('accepts a custom message', () {
      const exception = ParseException('Bad JSON');

      expect(exception.toString(), 'ParseException: Bad JSON');
    });
  });
}
