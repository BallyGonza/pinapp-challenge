import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/search_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/toggle_post_like.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_state.dart';

/// Manages post list loading, search, and like toggling.
class PostListCubit extends Cubit<PostListState> {
  /// Creates a [PostListCubit] with injected usecases.
  PostListCubit({
    required this._getPosts,
    required this._searchPosts,
    required this._togglePostLike,
  }) : super(const PostListState());

  final GetPosts _getPosts;
  final SearchPosts _searchPosts;
  final TogglePostLike _togglePostLike;

  /// Fetches posts and emits loading → success/failure.
  Future<void> loadPosts() async {
    emit(
      state.copyWith(
        status: PostListStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final posts = await _getPosts();
      emit(
        state.copyWith(
          status: PostListStatus.success,
          posts: posts,
          filteredPosts: posts,
          searchQuery: '',
          clearErrorMessage: true,
        ),
      );
    } on NetworkException catch (exception) {
      emit(
        state.copyWith(
          status: PostListStatus.failure,
          errorMessage: exception.message,
        ),
      );
    } on ServerException catch (exception) {
      emit(
        state.copyWith(
          status: PostListStatus.failure,
          errorMessage: exception.message,
        ),
      );
    } on ParseException catch (exception) {
      emit(
        state.copyWith(
          status: PostListStatus.failure,
          errorMessage: exception.message,
        ),
      );
    }
  }

  /// Filters the master post list by query and updates filteredPosts.
  void search(String query) {
    if (state.status != PostListStatus.success) {
      return;
    }

    final filteredPosts = _searchPosts(posts: state.posts, query: query);

    emit(
      state.copyWith(
        searchQuery: query,
        filteredPosts: filteredPosts,
      ),
    );
  }

  /// Toggles like for [postId] and re-applies the current search filter.
  void toggleLike(int postId) {
    if (state.status != PostListStatus.success) {
      return;
    }

    final updatedPosts = _togglePostLike(
      posts: state.posts,
      postId: postId,
    );
    final filteredPosts = _searchPosts(
      posts: updatedPosts,
      query: state.searchQuery,
    );

    emit(
      state.copyWith(
        posts: updatedPosts,
        filteredPosts: filteredPosts,
      ),
    );
  }
}
