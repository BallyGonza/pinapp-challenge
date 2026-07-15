import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_state.dart';

/// Displays the comments for the currently viewed post, sourced from a
/// native platform bridge.
class CommentsSection extends StatelessWidget {
  /// Creates a [CommentsSection].
  const CommentsSection({required this.postId, super.key});

  /// Identifier of the post whose comments are shown.
  final int postId;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Comments',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 12),
        BlocBuilder<CommentsCubit, CommentsState>(
          builder: (context, state) {
            return switch (state.status) {
              CommentsStatus.initial ||
              CommentsStatus.loading => const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: CircularProgressIndicator(),
                ),
              ),
              CommentsStatus.failure => _CommentsError(
                message: state.errorMessage ?? 'Failed to load comments',
                onRetry: () =>
                    context.read<CommentsCubit>().loadComments(postId),
              ),
              CommentsStatus.success when state.isEmpty => const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Text('No comments yet'),
              ),
              CommentsStatus.success => _CommentsList(
                comments: state.comments,
              ),
            };
          },
        ),
      ],
    );
  }
}

class _CommentsList extends StatelessWidget {
  const _CommentsList({required this.comments});

  final List<Comment> comments;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      children: comments
          .map(
            (comment) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(comment.name, style: theme.textTheme.titleSmall),
                  Text(
                    comment.email,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(comment.body),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _CommentsError extends StatelessWidget {
  const _CommentsError({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
