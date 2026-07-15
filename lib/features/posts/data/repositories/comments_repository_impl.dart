import 'package:pinapp_challenge/features/posts/data/datasources/comments_native_datasource.dart';
import 'package:pinapp_challenge/features/posts/data/datasources/models/comment_dto.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';
import 'package:pinapp_challenge/features/posts/domain/repositories/comments_repository.dart';

/// [CommentsRepository] implementation backed by a native datasource.
class CommentsRepositoryImpl implements CommentsRepository {
  /// Creates a [CommentsRepositoryImpl] with an injected native datasource.
  const CommentsRepositoryImpl({required this._datasource});

  final CommentsNativeDatasource _datasource;

  @override
  Future<List<Comment>> getComments(int postId) async {
    final dtos = await _datasource.fetchComments(postId);
    return dtos.map(_toEntity).toList();
  }

  Comment _toEntity(CommentDto dto) {
    return Comment(
      id: dto.id,
      postId: dto.postId,
      name: dto.name,
      email: dto.email,
      body: dto.body,
    );
  }
}
