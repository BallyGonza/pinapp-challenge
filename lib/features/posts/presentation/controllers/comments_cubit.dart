import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:pinapp_challenge/core/network/network_exceptions.dart';
import 'package:pinapp_challenge/features/posts/domain/usecases/get_comments.dart';
import 'package:pinapp_challenge/features/posts/presentation/controllers/comments_state.dart';

/// Manages loading of comments for a single post detail screen instance.
class CommentsCubit extends Cubit<CommentsState> {
  /// Creates a [CommentsCubit] with an injected [GetComments] usecase.
  CommentsCubit({required this._getComments})
    : super(const CommentsState());

  final GetComments _getComments;

  /// Fetches comments for [postId] and emits loading → success/failure.
  Future<void> loadComments(int postId) async {
    emit(
      state.copyWith(
        status: CommentsStatus.loading,
        clearErrorMessage: true,
      ),
    );

    try {
      final comments = await _getComments(postId);
      emit(
        state.copyWith(
          status: CommentsStatus.success,
          comments: comments,
          clearErrorMessage: true,
        ),
      );
    } on NetworkException catch (exception) {
      emit(
        state.copyWith(
          status: CommentsStatus.failure,
          errorMessage: exception.message,
        ),
      );
    } on ServerException catch (exception) {
      emit(
        state.copyWith(
          status: CommentsStatus.failure,
          errorMessage: exception.message,
        ),
      );
    } on ParseException catch (exception) {
      emit(
        state.copyWith(
          status: CommentsStatus.failure,
          errorMessage: exception.message,
        ),
      );
    }
  }
}
