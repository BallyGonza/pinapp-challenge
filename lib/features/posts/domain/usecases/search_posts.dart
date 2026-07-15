import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';

/// Filters posts by a search query.
class SearchPosts {
  /// Creates a [SearchPosts] usecase.
  const SearchPosts(this._repository);

  final PostRepository _repository;

  /// Returns [posts] filtered by [query].
  List<Post> call({
    required List<Post> posts,
    required String query,
  }) {
    return _repository.filterPosts(posts: posts, query: query);
  }
}
