import 'package:equatable/equatable.dart';
import 'package:pinapp_challenge/features/posts/domain/entities/comment.dart';

/// Status of the comments section on the post detail screen.
enum CommentsStatus {
  /// Before the first load attempt.
  initial,

  /// Fetching comments through the native platform bridge.
  loading,

  /// Comments loaded successfully.
  success,

  /// Failed to load comments.
  failure,
}

/// State for the comments cubit.
final class CommentsState extends Equatable {
  /// Creates a [CommentsState].
  const CommentsState({
    this.status = CommentsStatus.initial,
    this.comments = const [],
    this.errorMessage,
  });

  /// Current loading lifecycle status.
  final CommentsStatus status;

  /// Loaded comments for the current post.
  final List<Comment> comments;

  /// Error message when [status] is [CommentsStatus.failure].
  final String? errorMessage;

  /// Whether the fetch succeeded but returned no comments.
  bool get isEmpty => status == CommentsStatus.success && comments.isEmpty;

  /// Returns a copy with the given fields replaced.
  CommentsState copyWith({
    CommentsStatus? status,
    List<Comment>? comments,
    String? errorMessage,
    bool clearErrorMessage = false,
  }) {
    return CommentsState(
      status: status ?? this.status,
      comments: comments ?? this.comments,
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
    );
  }

  @override
  List<Object?> get props => [status, comments, errorMessage];
}
