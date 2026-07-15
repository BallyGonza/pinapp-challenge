import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/comments_repository.dart';

/// Fetches comments for a given post.
class GetComments {
  /// Creates a [GetComments] usecase.
  const GetComments(this._repository);

  final CommentsRepository _repository;

  /// Returns all comments for the post matching [postId].
  Future<List<Comment>> call(int postId) => _repository.getComments(postId);
}
