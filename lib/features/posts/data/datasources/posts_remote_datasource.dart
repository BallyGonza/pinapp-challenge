import 'package:dio/dio.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/models/post_dto.dart';

/// Contract for fetching posts from the remote API.
// ignore: one_member_abstracts — kept for mocktail-based unit tests.
abstract class PostsRemoteDatasource {
  /// Fetches all posts from `GET /posts`.
  Future<List<PostDto>> fetchPosts();
}

/// [PostsRemoteDatasource] implementation backed by [Dio].
class PostsRemoteDatasourceImpl implements PostsRemoteDatasource {
  /// Creates a [PostsRemoteDatasourceImpl] with an injected HTTP client.
  PostsRemoteDatasourceImpl({required this._dio});

  final Dio _dio;

  @override
  Future<List<PostDto>> fetchPosts() async {
    try {
      final response = await _dio.get<dynamic>('/posts');
      final data = response.data;

      if (data is! List<dynamic>) {
        throw const ParseException();
      }

      return data.map(_parsePostDto).toList();
    } on DioException catch (exception) {
      throw _mapDioException(exception);
    } on ParseException {
      rethrow;
    }
  }

  PostDto _parsePostDto(dynamic item) {
    if (item is! Map<String, dynamic>) {
      throw const ParseException();
    }

    try {
      return PostDto.fromJson(item);
    } on FormatException {
      throw const ParseException();
    }
  }

  Exception _mapDioException(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
      case DioExceptionType.transformTimeout:
        return const NetworkException();
      case DioExceptionType.badResponse:
        return ServerException(
          statusCode: exception.response?.statusCode,
        );
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const NetworkException();
    }
  }
}
