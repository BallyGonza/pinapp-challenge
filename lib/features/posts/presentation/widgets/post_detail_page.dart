import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/comments_native_datasource.dart';
import 'package:pinapp_challenge/features/posts/data/repositories/comments_repository_impl.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_comments.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_detail_view.dart';

/// Entry page for the post detail feature.
///
/// Wires the comments dependencies (native datasource → repository →
/// usecase → cubit) and triggers the initial load. The post/like state is
/// read from the post list cubit already provided by the navigating route —
/// this page does not create one.
class PostDetailPage extends StatelessWidget {
  /// Creates a [PostDetailPage] for the post matching [postId].
  const PostDetailPage({required this.postId, super.key});

  /// Identifier of the post to display.
  final int postId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        const datasource = CommentsNativeDatasourceImpl();
        const repository = CommentsRepositoryImpl(datasource: datasource);

        return CommentsCubit(getComments: const GetComments(repository))
          ..loadComments(postId);
      },
      child: PostDetailView(postId: postId),
    );
  }
}
