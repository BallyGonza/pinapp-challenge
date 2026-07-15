import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_state.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_detail_page.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_list_item.dart';

/// Dumb view that renders the post list based on [PostListCubit] state.
class PostListView extends StatelessWidget {
  /// Creates a [PostListView].
  const PostListView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Posts'),
      ),
      body: BlocBuilder<PostListCubit, PostListState>(
        builder: (context, state) {
          return switch (state.status) {
            PostListStatus.initial || PostListStatus.loading => const Center(
              child: CircularProgressIndicator(),
            ),
            PostListStatus.failure => _PostListError(
              message: state.errorMessage ?? 'Something went wrong',
              onRetry: () => context.read<PostListCubit>().loadPosts(),
            ),
            PostListStatus.success => _PostListContent(state: state),
          };
        },
      ),
    );
  }
}

class _PostListContent extends StatelessWidget {
  const _PostListContent({required this.state});

  final PostListState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<PostListCubit>();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search posts...',
              prefixIcon: Icon(Icons.search),
            ),
            onChanged: cubit.search,
          ),
        ),
        if (state.isEmptySearchResult)
          const Expanded(
            child: Center(
              child: Text('No posts match your search'),
            ),
          )
        else
          Expanded(
            child: ListView.builder(
              itemCount: state.filteredPosts.length,
              itemBuilder: (context, index) {
                final post = state.filteredPosts[index];

                return PostListItem(
                  post: post,
                  onLikePressed: () => cubit.toggleLike(post.id),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => BlocProvider<PostListCubit>.value(
                        value: cubit,
                        child: PostDetailPage(postId: post.id),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _PostListError extends StatelessWidget {
  const _PostListError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: onRetry,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
