import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/search_posts.dart';

class _MockPostRepository extends Mock implements PostRepository {}

void main() {
  late _MockPostRepository repository;
  late SearchPosts searchPosts;

  const posts = [
    Post(id: 1, userId: 1, title: 'Hello', body: 'World'),
    Post(id: 2, userId: 2, title: 'Other', body: 'Text'),
  ];

  setUp(() {
    repository = _MockPostRepository();
    searchPosts = SearchPosts(repository);
  });

  group('SearchPosts', () {
    test('delegates to repository filterPosts', () {
      when(
        () => repository.filterPosts(posts: posts, query: 'hello'),
      ).thenReturn([posts.first]);

      final result = searchPosts(posts: posts, query: 'hello');

      expect(result, [posts.first]);
      verify(() => repository.filterPosts(posts: posts, query: 'hello'))
          .called(1);
    });

    test('returns all posts when query is empty', () {
      when(
        () => repository.filterPosts(posts: posts, query: ''),
      ).thenReturn(posts);

      final result = searchPosts(posts: posts, query: '');

      expect(result, posts);
    });

    test('returns empty list when nothing matches', () {
      when(
        () => repository.filterPosts(posts: posts, query: 'nomatch'),
      ).thenReturn([]);

      final result = searchPosts(posts: posts, query: 'nomatch');

      expect(result, isEmpty);
    });
  });
}
