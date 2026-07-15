import 'package:flutter_test/flutter_test.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_state.dart';

void main() {
  const comment = Comment(
    id: 1,
    postId: 10,
    name: 'Jane Doe',
    email: 'jane@example.com',
    body: 'Great post!',
  );

  group('CommentsState.copyWith', () {
    test('keeps existing fields when no arguments are provided', () {
      const state = CommentsState(
        status: CommentsStatus.failure,
        comments: [comment],
        errorMessage: 'Failed',
      );

      final result = state.copyWith();

      expect(result, state);
    });

    test('keeps existing error message when not cleared or replaced', () {
      const state = CommentsState(
        status: CommentsStatus.failure,
        errorMessage: 'Failed',
      );

      final result = state.copyWith(status: CommentsStatus.loading);

      expect(result.errorMessage, 'Failed');
      expect(result.status, CommentsStatus.loading);
    });

    test('clears the error message when clearErrorMessage is true', () {
      const state = CommentsState(
        status: CommentsStatus.failure,
        errorMessage: 'Failed',
      );

      final result = state.copyWith(clearErrorMessage: true);

      expect(result.errorMessage, isNull);
    });
  });

  group('CommentsState.isEmpty', () {
    test('is true only when status is success and comments is empty', () {
      expect(
        const CommentsState(status: CommentsStatus.success).isEmpty,
        isTrue,
      );
      expect(
        const CommentsState(
          status: CommentsStatus.success,
          comments: [comment],
        ).isEmpty,
        isFalse,
      );
      expect(
        const CommentsState(status: CommentsStatus.loading).isEmpty,
        isFalse,
      );
    });
  });
}
