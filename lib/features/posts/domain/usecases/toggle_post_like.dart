import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';

/// Toggles the like state for a post.
class TogglePostLike {
  /// Creates a [TogglePostLike] usecase.
  const TogglePostLike(this._repository);

  final PostRepository _repository;

  /// Returns an updated list with the like toggled for [postId].
  List<Post> call({
    required List<Post> posts,
    required int postId,
  }) {
    return _repository.toggleLike(posts: posts, postId: postId);
  }
}
