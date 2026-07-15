import 'package:equatable/equatable.dart';

/// Data transfer object for a comment received over the native platform
/// channel.
final class CommentDto extends Equatable {
  /// Creates a [CommentDto].
  const CommentDto({
    required this.id,
    required this.postId,
    required this.name,
    required this.email,
    required this.body,
  });

  /// Creates a [CommentDto] from a method channel result map.
  ///
  /// Method channel maps are decoded as `Map<Object?, Object?>`, not
  /// `Map<String, dynamic>`, hence the explicit runtime checks below.
  factory CommentDto.fromJson(Map<Object?, Object?> json) {
    final id = json['id'];
    final postId = json['postId'];
    final name = json['name'];
    final email = json['email'];
    final body = json['body'];

    if (id is! int ||
        postId is! int ||
        name is! String ||
        email is! String ||
        body is! String) {
      throw const FormatException('Invalid comment payload');
    }

    return CommentDto(
      id: id,
      postId: postId,
      name: name,
      email: email,
      body: body,
    );
  }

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
