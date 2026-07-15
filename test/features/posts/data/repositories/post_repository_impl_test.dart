import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/models/post_dto.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/posts_remote_datasource.dart';
import 'package:pinapp_challenge/features/posts/data/repositories/post_repository_impl.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';

class _MockPostsRemoteDatasource extends Mock
    implements PostsRemoteDatasource {}

void main() {
  late _MockPostsRemoteDatasource remoteDatasource;
  late PostRepositoryImpl repository;

  const sampleDtos = [
    PostDto(
      id: 1,
      userId: 10,
      title: 'Hello World',
      body: 'Body content here',
    ),
    PostDto(
      id: 2,
      userId: 20,
      title: 'Another Post',
      body: 'More content',
    ),
  ];

  setUp(() {
    remoteDatasource = _MockPostsRemoteDatasource();
    repository = PostRepositoryImpl(remoteDatasource: remoteDatasource);
  });

  group('PostRepositoryImpl', () {
    group('getPosts', () {
      test('maps DTOs to entities with isLiked false', () async {
        when(remoteDatasource.fetchPosts).thenAnswer((_) async => sampleDtos);

        final result = await repository.getPosts();

        expect(result, [
          const Post(
            id: 1,
            userId: 10,
            title: 'Hello World',
            body: 'Body content here',
          ),
          const Post(
            id: 2,
            userId: 20,
            title: 'Another Post',
            body: 'More content',
          ),
        ]);
      });

      test('propagates datasource exceptions', () async {
        when(remoteDatasource.fetchPosts).thenThrow(const NetworkException());

        expect(
          repository.getPosts,
          throwsA(isA<NetworkException>()),
        );
      });
    });

    group('filterPosts', () {
      const posts = [
        Post(id: 1, userId: 1, title: 'Hello World', body: 'First body'),
        Post(id: 2, userId: 2, title: 'Another', body: 'World inside body'),
      ];

      test('matches title case-insensitively', () {
        final result = repository.filterPosts(posts: posts, query: 'hello');

        expect(result, [posts.first]);
      });

      test('matches body case-insensitively', () {
        final result = repository.filterPosts(posts: posts, query: 'WORLD');

        expect(result, posts);
      });

      test('returns all posts when query is empty', () {
        final result = repository.filterPosts(posts: posts, query: '');

        expect(result, posts);
      });

      test('returns empty list when nothing matches', () {
        final result = repository.filterPosts(posts: posts, query: 'xyz');

        expect(result, isEmpty);
      });
    });

    group('toggleLike', () {
      const posts = [
        Post(id: 1, userId: 1, title: 'A', body: 'A'),
        Post(id: 2, userId: 2, title: 'B', body: 'B', isLiked: true),
      ];

      test('flips isLiked for matching postId', () {
        final result = repository.toggleLike(posts: posts, postId: 1);

        expect(result[0].isLiked, isTrue);
        expect(result[1].isLiked, isTrue);
      });

      test('returns unchanged list when id not found', () {
        final result = repository.toggleLike(posts: posts, postId: 99);

        expect(result, posts);
      });
    });
  });
}
