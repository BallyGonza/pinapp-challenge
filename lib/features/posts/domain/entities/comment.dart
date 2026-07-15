import 'package:equatable/equatable.dart';

/// Domain entity representing a comment on a post.
final class Comment extends Equatable {
  /// Creates a [Comment].
  const Comment({
    required this.id,
    required this.postId,
    required this.name,
    required this.email,
    required this.body,
  });

  /// Unique comment identifier.
  final int id;

  /// Identifier of the post this comment belongs to.
  final int postId;

  /// Commenter's display name.
  final String name;

  /// Commenter's email address.
  final String email;

  /// Comment content.
  final String body;

  @override
  List<Object?> get props => [id, postId, name, email, body];
}
