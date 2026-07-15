import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/comments_native_datasource.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(commentsMethodChannelName);
  late CommentsNativeDatasourceImpl datasource;

  void setHandler(Future<Object?> Function(MethodCall call) handler) {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, handler);
  }

  setUp(() {
    datasource = const CommentsNativeDatasourceImpl();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  group('CommentsNativeDatasourceImpl', () {
    test('fetchComments returns parsed CommentDto list on success', () async {
      setHandler((call) async {
        expect(call.method, 'getComments');
        expect(call.arguments, {'postId': 10});
        return [
          {
            'id': 1,
            'postId': 10,
            'name': 'Jane Doe',
            'email': 'jane@example.com',
            'body': 'Great post!',
          },
        ];
      });

      final result = await datasource.fetchComments(10);

      expect(result, hasLength(1));
      expect(result.first.id, 1);
      expect(result.first.postId, 10);
      expect(result.first.name, 'Jane Doe');
      expect(result.first.email, 'jane@example.com');
      expect(result.first.body, 'Great post!');
    });

    test('fetchComments throws NetworkException on NETWORK_ERROR', () async {
      setHandler((call) async {
        throw PlatformException(code: 'NETWORK_ERROR');
      });

      await expectLater(
        datasource.fetchComments(10),
        throwsA(isA<NetworkException>()),
      );
    });

    test('fetchComments throws ServerException on SERVER_ERROR', () async {
      setHandler((call) async {
        throw PlatformException(code: 'SERVER_ERROR');
      });

      await expectLater(
        datasource.fetchComments(10),
        throwsA(isA<ServerException>()),
      );
    });

    test('fetchComments throws ParseException on PARSE_ERROR', () async {
      setHandler((call) async {
        throw PlatformException(code: 'PARSE_ERROR');
      });

      await expectLater(
        datasource.fetchComments(10),
        throwsA(isA<ParseException>()),
      );
    });

    test('fetchComments falls back to NetworkException on unknown code', () {
      setHandler((call) async {
        throw PlatformException(code: 'SOMETHING_ELSE');
      });

      expect(
        datasource.fetchComments(10),
        throwsA(isA<NetworkException>()),
      );
    });

    test('fetchComments throws ParseException on malformed item', () async {
      setHandler((call) async {
        return [
          {'unexpected': 'shape'},
        ];
      });

      await expectLater(
        datasource.fetchComments(10),
        throwsA(isA<ParseException>()),
      );
    });

    test('fetchComments throws ParseException when result is null', () async {
      setHandler((call) async => null);

      await expectLater(
        datasource.fetchComments(10),
        throwsA(isA<ParseException>()),
      );
    });
  });
}
