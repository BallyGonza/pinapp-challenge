import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';

/// Contract for post data and in-memory transformations.
abstract class PostRepository {
  /// Fetches all posts from the remote API.
  Future<List<Post>> getPosts();

  /// Returns posts whose title or body contain the query (case-insensitive).
  ///
  /// If the query is empty, returns the input list unchanged.
  List<Post> filterPosts({
    required List<Post> posts,
    required String query,
  });

  /// Toggles isLiked for the post matching postId in the input list.
  List<Post> toggleLike({
    required List<Post> posts,
    required int postId,
  });
}
