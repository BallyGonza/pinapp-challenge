import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';

/// Fetches all posts from the repository.
class GetPosts {
  /// Creates a [GetPosts] usecase.
  const GetPosts(this._repository);

  final PostRepository _repository;

  /// Returns all posts from the remote source.
  Future<List<Post>> call() => _repository.getPosts();
}
