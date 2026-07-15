import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/toggle_post_like.dart';

class _MockPostRepository extends Mock implements PostRepository {}

void main() {
  late _MockPostRepository repository;
  late TogglePostLike togglePostLike;

  const posts = [
    Post(id: 1, userId: 1, title: 'A', body: 'A'),
    Post(id: 2, userId: 2, title: 'B', body: 'B', isLiked: true),
  ];

  setUp(() {
    repository = _MockPostRepository();
    togglePostLike = TogglePostLike(repository);
  });

  group('TogglePostLike', () {
    test('delegates to repository toggleLike to turn like on', () {
      final likedPosts = [
        posts[0].copyWith(isLiked: true),
        posts[1],
      ];

      when(
        () => repository.toggleLike(posts: posts, postId: 1),
      ).thenReturn(likedPosts);

      final result = togglePostLike(posts: posts, postId: 1);

      expect(result.first.isLiked, isTrue);
    });

    test('delegates to repository toggleLike to turn like off', () {
      final unlikedPosts = [
        posts[0],
        posts[1].copyWith(isLiked: false),
      ];

      when(
        () => repository.toggleLike(posts: posts, postId: 2),
      ).thenReturn(unlikedPosts);

      final result = togglePostLike(posts: posts, postId: 2);

      expect(result[1].isLiked, isFalse);
    });

    test('returns unchanged list when id not found', () {
      when(
        () => repository.toggleLike(posts: posts, postId: 99),
      ).thenReturn(posts);

      final result = togglePostLike(posts: posts, postId: 99);

      expect(result, posts);
    });
  });
}
