import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/posts_remote_datasource.dart';

void main() {
  late Dio dio;
  late PostsRemoteDatasourceImpl datasource;

  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'https://example.com'));
    datasource = PostsRemoteDatasourceImpl(dio: dio);
  });

  group('PostsRemoteDatasourceImpl', () {
    test('fetchPosts returns parsed PostDto list on success', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<List<dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: [
                  {
                    'userId': 1,
                    'id': 1,
                    'title': 'Test title',
                    'body': 'Test body',
                  },
                ],
              ),
            );
          },
        ),
      );

      final result = await datasource.fetchPosts();

      expect(result, hasLength(1));
      expect(result.first.id, 1);
      expect(result.first.userId, 1);
      expect(result.first.title, 'Test title');
      expect(result.first.body, 'Test body');
    });

    test('fetchPosts throws NetworkException on connection timeout', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.connectionTimeout,
              ),
            );
          },
        ),
      );

      expect(
        datasource.fetchPosts,
        throwsA(isA<NetworkException>()),
      );
    });

    test('fetchPosts throws ServerException on 500 response', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.reject(
              DioException(
                requestOptions: options,
                type: DioExceptionType.badResponse,
                response: Response<void>(
                  requestOptions: options,
                  statusCode: 500,
                ),
              ),
            );
          },
        ),
      );

      expect(
        datasource.fetchPosts,
        throwsA(
          isA<ServerException>().having(
            (exception) => exception.statusCode,
            'statusCode',
            500,
          ),
        ),
      );
    });

    test('fetchPosts throws ParseException on malformed JSON', () async {
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: {'invalid': 'shape'},
              ),
            );
          },
        ),
      );

      expect(
        datasource.fetchPosts,
        throwsA(isA<ParseException>()),
      );
    });
  });
}
