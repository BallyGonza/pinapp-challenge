import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/comments_repository.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_comments.dart';

class _MockCommentsRepository extends Mock implements CommentsRepository {}

void main() {
  late _MockCommentsRepository repository;
  late GetComments getComments;

  const comments = [
    Comment(
      id: 1,
      postId: 10,
      name: 'Jane Doe',
      email: 'jane@example.com',
      body: 'Great post!',
    ),
  ];

  setUp(() {
    repository = _MockCommentsRepository();
    getComments = GetComments(repository);
  });

  group('GetComments', () {
    test('returns comments from repository on success', () async {
      when(() => repository.getComments(10)).thenAnswer((_) async => comments);

      final result = await getComments(10);

      expect(result, comments);
      verify(() => repository.getComments(10)).called(1);
    });

    test('propagates repository failure', () async {
      when(() => repository.getComments(10)).thenAnswer(
        (_) => Future<List<Comment>>.error(const NetworkException()),
      );

      await expectLater(getComments(10), throwsA(isA<NetworkException>()));
    });
  });
}
