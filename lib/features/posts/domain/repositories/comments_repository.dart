import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';

/// Contract for fetching comments for a post via the native platform bridge.
// ignore: one_member_abstracts — kept for mocktail-based unit tests.
abstract class CommentsRepository {
  /// Fetches all comments for the post matching [postId].
  Future<List<Comment>> getComments(int postId);
}
