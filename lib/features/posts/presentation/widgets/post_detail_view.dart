import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_state.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/comments_section.dart';

/// Dumb view that renders a single post's full content, like button, and
/// comments section, sourced from the shared [PostListCubit] state.
class PostDetailView extends StatelessWidget {
  /// Creates a [PostDetailView] for the post matching [postId].
  const PostDetailView({required this.postId, super.key});

  /// Identifier of the post to display.
  final int postId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Post detail'),
      ),
      body: BlocBuilder<PostListCubit, PostListState>(
        builder: (context, state) {
          final post = state.postById(postId);

          if (post == null) {
            return const Center(child: Text('Post not found'));
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                post.title,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'by user #${post.userId}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              Text(post.body),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () =>
                    context.read<PostListCubit>().toggleLike(post.id),
                icon: Icon(
                  post.isLiked ? Icons.favorite : Icons.favorite_border,
                  color: post.isLiked
                      ? Theme.of(context).colorScheme.error
                      : null,
                ),
                label: Text(post.isLiked ? 'Liked' : 'Like'),
              ),
              const Divider(height: 32),
              CommentsSection(postId: post.id),
            ],
          );
        },
      ),
    );
  }
}
