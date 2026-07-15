import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/search_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/toggle_post_like.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_state.dart';

class _MockGetPosts extends Mock implements GetPosts {}

class _MockSearchPosts extends Mock implements SearchPosts {}

class _MockTogglePostLike extends Mock implements TogglePostLike {}

void main() {
  late _MockGetPosts getPosts;
  late _MockSearchPosts searchPosts;
  late _MockTogglePostLike togglePostLike;

  const firstPost = Post(
    id: 1,
    userId: 1,
    title: 'Hello World',
    body: 'First',
  );
  const secondPost = Post(
    id: 2,
    userId: 2,
    title: 'Another',
    body: 'Second',
  );
  const posts = [firstPost, secondPost];

  setUp(() {
    getPosts = _MockGetPosts();
    searchPosts = _MockSearchPosts();
    togglePostLike = _MockTogglePostLike();
  });

  PostListCubit buildCubit() {
    return PostListCubit(
      getPosts: getPosts,
      searchPosts: searchPosts,
      togglePostLike: togglePostLike,
    );
  }

  group('PostListCubit', () {
    blocTest<PostListCubit, PostListState>(
      'loadPosts emits loading then success',
      build: buildCubit,
      act: (cubit) async {
        when(getPosts.call).thenAnswer((_) async => posts);
        await cubit.loadPosts();
      },
      expect: () => [
        const PostListState(status: PostListStatus.loading),
        const PostListState(
          status: PostListStatus.success,
          posts: posts,
          filteredPosts: posts,
        ),
      ],
    );

    blocTest<PostListCubit, PostListState>(
      'loadPosts emits loading then failure on NetworkException',
      build: buildCubit,
      act: (cubit) async {
        when(getPosts.call).thenThrow(const NetworkException('Offline'));
        await cubit.loadPosts();
      },
      expect: () => [
        const PostListState(status: PostListStatus.loading),
        const PostListState(
          status: PostListStatus.failure,
          errorMessage: 'Offline',
        ),
      ],
    );

    blocTest<PostListCubit, PostListState>(
      'loadPosts emits loading then failure on ServerException',
      build: buildCubit,
      act: (cubit) async {
        when(getPosts.call).thenThrow(
          const ServerException(message: 'Server down'),
        );
        await cubit.loadPosts();
      },
      expect: () => [
        const PostListState(status: PostListStatus.loading),
        const PostListState(
          status: PostListStatus.failure,
          errorMessage: 'Server down',
        ),
      ],
    );

    blocTest<PostListCubit, PostListState>(
      'loadPosts emits loading then failure on ParseException',
      build: buildCubit,
      act: (cubit) async {
        when(getPosts.call).thenThrow(const ParseException('Bad data'));
        await cubit.loadPosts();
      },
      expect: () => [
        const PostListState(status: PostListStatus.loading),
        const PostListState(
          status: PostListStatus.failure,
          errorMessage: 'Bad data',
        ),
      ],
    );

    blocTest<PostListCubit, PostListState>(
      'search filters list correctly',
      build: buildCubit,
      seed: () => const PostListState(
        status: PostListStatus.success,
        posts: posts,
        filteredPosts: posts,
      ),
      act: (cubit) {
        when(
          () => searchPosts(posts: posts, query: 'hello'),
        ).thenReturn([firstPost]);
        cubit.search('hello');
      },
      expect: () => [
        const PostListState(
          status: PostListStatus.success,
          posts: posts,
          filteredPosts: [firstPost],
          searchQuery: 'hello',
        ),
      ],
    );

    blocTest<PostListCubit, PostListState>(
      'search with empty query restores full list',
      build: buildCubit,
      seed: () => const PostListState(
        status: PostListStatus.success,
        posts: posts,
        filteredPosts: [firstPost],
        searchQuery: 'hello',
      ),
      act: (cubit) {
        when(
          () => searchPosts(posts: posts, query: ''),
        ).thenReturn(posts);
        cubit.search('');
      },
      expect: () => [
        const PostListState(
          status: PostListStatus.success,
          posts: posts,
          filteredPosts: posts,
        ),
      ],
    );

    blocTest<PostListCubit, PostListState>(
      'toggleLike updates item and preserves search filter',
      build: buildCubit,
      seed: () => const PostListState(
        status: PostListStatus.success,
        posts: posts,
        filteredPosts: [firstPost],
        searchQuery: 'hello',
      ),
      act: (cubit) {
        final updatedPosts = [
          firstPost.copyWith(isLiked: true),
          secondPost,
        ];

        when(
          () => togglePostLike(posts: posts, postId: 1),
        ).thenReturn(updatedPosts);
        when(
          () => searchPosts(posts: updatedPosts, query: 'hello'),
        ).thenReturn([updatedPosts.first]);

        cubit.toggleLike(1);
      },
      expect: () => [
        PostListState(
          status: PostListStatus.success,
          posts: [
            firstPost.copyWith(isLiked: true),
            secondPost,
          ],
          filteredPosts: [
            firstPost.copyWith(isLiked: true),
          ],
          searchQuery: 'hello',
        ),
      ],
    );
  });
}
