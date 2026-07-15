import 'package:equatable/equatable.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';

/// Status of the post list screen.
enum PostListStatus {
  /// Before the first load attempt.
  initial,

  /// Fetching posts from the API.
  loading,

  /// Posts loaded successfully.
  success,

  /// Failed to load posts.
  failure,
}

/// State for the post list cubit.
final class PostListState extends Equatable {
  /// Creates a [PostListState].
  const PostListState({
    this.status = PostListStatus.initial,
    this.posts = const [],
    this.filteredPosts = const [],
    this.searchQuery = '',
    this.errorMessage,
  });

  /// Current loading lifecycle status.
  final PostListStatus status;

  /// Master list including like state.
  final List<Post> posts;

  /// View model after search filter is applied.
  final List<Post> filteredPosts;

  /// Current search query text.
  final String searchQuery;

  /// Error message when [status] is [PostListStatus.failure].
  final String? errorMessage;

  /// Whether the search returned no results.
  bool get isEmptySearchResult =>
      status == PostListStatus.success &&
      searchQuery.isNotEmpty &&
      filteredPosts.isEmpty;

  /// Returns the post matching [id] from the master list, or null if not
  /// found (e.g. a stale reference after the list has been reloaded).
  Post? postById(int id) {
    for (final post in posts) {
      if (post.id == id) {
        return post;
      }
    }
    return null;
  }

  /// Returns a copy with the given fields replaced.
  PostListState copyWith({
    PostListStatus? status,
    List<Post>? posts,
    List<Post>? filteredPosts,
    String? searchQuery,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return PostListState(
      status: status ?? this.status,
      posts: posts ?? this.posts,
      filteredPosts: filteredPosts ?? this.filteredPosts,
      searchQuery: searchQuery ?? this.searchQuery,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [
    status,
    posts,
    filteredPosts,
    searchQuery,
    errorMessage,
  ];
}
