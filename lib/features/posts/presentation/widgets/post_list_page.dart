import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/posts_remote_datasource.dart';
import 'package:pinapp_challenge/features/posts/data/repositories/post_repository_impl.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/search_posts.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/toggle_post_like.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/post_list_cubit.dart';
import 'package:pinapp_challenge/features/posts/presentation/widgets/post_list_view.dart';

/// Entry page for the post list feature.
///
/// Provides [BlocProvider] and wires dependencies via constructor injection.
class PostListPage extends StatelessWidget {
  /// Creates a [PostListPage] with an injected [dio] client.
  const PostListPage({required this.dio, super.key});

  /// Shared HTTP client for the posts datasource.
  final Dio dio;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final remoteDatasource = PostsRemoteDatasourceImpl(dio: dio);
        final repository = PostRepositoryImpl(
          remoteDatasource: remoteDatasource,
        );

        return PostListCubit(
          getPosts: GetPosts(repository),
          searchPosts: SearchPosts(repository),
          togglePostLike: TogglePostLike(repository),
        )..loadPosts();
      },
      child: const PostListView(),
    );
  }
}
