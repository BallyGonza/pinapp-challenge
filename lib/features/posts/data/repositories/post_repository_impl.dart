import 'package:pinapp_challenge/features/posts/data/datasources/models/post_dto.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/posts_remote_datasource.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/post.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/post_repository.dart';

/// [PostRepository] implementation backed by a remote datasource.
class PostRepositoryImpl implements PostRepository {
  /// Creates a [PostRepositoryImpl] with an injected remote datasource.
  PostRepositoryImpl({required this._remoteDatasource});

  final PostsRemoteDatasource _remoteDatasource;

  @override
  Future<List<Post>> getPosts() async {
    final dtos = await _remoteDatasource.fetchPosts();
    return dtos.map(_toEntity).toList();
  }

  @override
  List<Post> filterPosts({
    required List<Post> posts,
    required String query,
  }) {
    final normalizedQuery = query.trim().toLowerCase();

    if (normalizedQuery.isEmpty) {
      return posts;
    }

    return posts
        .where(
          (post) =>
              post.title.toLowerCase().contains(normalizedQuery) ||
              post.body.toLowerCase().contains(normalizedQuery),
        )
        .toList();
  }

  @override
  List<Post> toggleLike({
    required List<Post> posts,
    required int postId,
  }) {
    return posts
        .map(
          (post) => post.id == postId
              ? post.copyWith(isLiked: !post.isLiked)
              : post,
        )
        .toList();
  }

  Post _toEntity(PostDto dto) {
    return Post(
      id: dto.id,
      userId: dto.userId,
      title: dto.title,
      body: dto.body,
    );
  }
}
