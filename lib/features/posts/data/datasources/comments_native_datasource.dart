import 'package:flutter/services.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/models/comment_dto.dart';

/// Name of the platform channel used to fetch comments natively.
///
/// Comment fetching is delegated entirely to native code (Kotlin/Swift) —
/// this datasource never performs an HTTP request itself.
const String commentsMethodChannelName =
    'com.example.pinapp_challenge/comments';

/// Contract for fetching comments through the native platform bridge.
// ignore: one_member_abstracts — kept for mocktail-based unit tests.
abstract class CommentsNativeDatasource {
  /// Fetches all comments for [postId].
  Future<List<CommentDto>> fetchComments(int postId);
}

/// [CommentsNativeDatasource] implementation backed by a [MethodChannel].
class CommentsNativeDatasourceImpl implements CommentsNativeDatasource {
  /// Creates a [CommentsNativeDatasourceImpl].
  ///
  /// A channel can be injected for testing; defaults to the production
  /// platform channel.
  const CommentsNativeDatasourceImpl({
    this._channel = const MethodChannel(commentsMethodChannelName),
  });

  final MethodChannel _channel;

  @override
  Future<List<CommentDto>> fetchComments(int postId) async {
    try {
      final result = await _channel.invokeMethod<List<Object?>>(
        'getComments',
        <String, Object?>{'postId': postId},
      );

      if (result == null) {
        throw const ParseException();
      }

      return result.map(_parseCommentDto).toList();
    } on PlatformException catch (exception) {
      throw _mapPlatformException(exception);
    } on ParseException {
      rethrow;
    }
  }

  CommentDto _parseCommentDto(Object? item) {
    if (item is! Map<Object?, Object?>) {
      throw const ParseException();
    }

    try {
      return CommentDto.fromJson(item);
    } on FormatException {
      throw const ParseException();
    }
  }

  Exception _mapPlatformException(PlatformException exception) {
    switch (exception.code) {
      case 'NETWORK_ERROR':
        return const NetworkException();
      case 'SERVER_ERROR':
        return const ServerException();
      case 'PARSE_ERROR':
        return const ParseException();
      default:
        return const NetworkException();
    }
  }
}
