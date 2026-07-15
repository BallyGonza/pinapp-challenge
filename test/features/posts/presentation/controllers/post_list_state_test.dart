import 'package:flutter_test/flutter_test.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_state.dart';

void main() {
  const firstPost = Post(id: 1, userId: 1, title: 'First', body: 'Body 1');
  const secondPost = Post(id: 2, userId: 2, title: 'Second', body: 'Body 2');

  group('PostListState.postById', () {
    test('returns the matching post', () {
      const state = PostListState(
        status: PostListStatus.success,
        posts: [firstPost, secondPost],
      );

      expect(state.postById(2), secondPost);
    });

    test('returns null when no post matches', () {
      const state = PostListState(
        status: PostListStatus.success,
        posts: [firstPost, secondPost],
      );

      expect(state.postById(99), isNull);
    });

    test('returns null when posts list is empty', () {
      const state = PostListState();

      expect(state.postById(1), isNull);
    });
  });
}
