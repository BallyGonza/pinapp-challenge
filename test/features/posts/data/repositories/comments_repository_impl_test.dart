import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/comments_native_datasource.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/models/comment_dto.dart';
import 'package:pinapp_challenge/features/posts/data/repositories/comments_repository_impl.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';

class _MockCommentsNativeDatasource extends Mock
    implements CommentsNativeDatasource {}

void main() {
  late _MockCommentsNativeDatasource datasource;
  late CommentsRepositoryImpl repository;

  const sampleDtos = [
    CommentDto(
      id: 1,
      postId: 10,
      name: 'Jane Doe',
      email: 'jane@example.com',
      body: 'Great post!',
    ),
  ];

  setUp(() {
    datasource = _MockCommentsNativeDatasource();
    repository = CommentsRepositoryImpl(datasource: datasource);
  });

  group('CommentsRepositoryImpl', () {
    test('maps DTOs to entities', () async {
      when(() => datasource.fetchComments(10)).thenAnswer(
        (_) async => sampleDtos,
      );

      final result = await repository.getComments(10);

      expect(result, [
        const Comment(
          id: 1,
          postId: 10,
          name: 'Jane Doe',
          email: 'jane@example.com',
          body: 'Great post!',
        ),
      ]);
    });

    test('propagates datasource exceptions unchanged', () async {
      when(() => datasource.fetchComments(10)).thenAnswer(
        (_) => Future<List<CommentDto>>.error(const NetworkException()),
      );

      await expectLater(
        repository.getComments(10),
        throwsA(isA<NetworkException>()),
      );
    });
  });
}
