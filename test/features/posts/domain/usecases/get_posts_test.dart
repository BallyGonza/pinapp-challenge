import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_posts.dart';

class _MockPostRepository extends Mock implements PostRepository {}

void main() {
  late _MockPostRepository repository;
  late GetPosts getPosts;

  const posts = [
    Post(id: 1, userId: 1, title: 'Title', body: 'Body'),
  ];

  setUp(() {
    repository = _MockPostRepository();
    getPosts = GetPosts(repository);
  });

  group('GetPosts', () {
    test('returns posts from repository on success', () async {
      when(() => repository.getPosts()).thenAnswer((_) async => posts);

      final result = await getPosts();

      expect(result, posts);
      verify(() => repository.getPosts()).called(1);
    });

    test('propagates repository failure', () async {
      when(() => repository.getPosts()).thenAnswer(
        (_) => Future<List<Post>>.error(const ServerException()),
      );

      await expectLater(getPosts(), throwsA(isA<ServerException>()));
    });
  });
}
