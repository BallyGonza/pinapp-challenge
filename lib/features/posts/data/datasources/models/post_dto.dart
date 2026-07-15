import 'package:equatable/equatable.dart';

/// Data transfer object for a post from the remote API.
final class PostDto extends Equatable {
  /// Creates a [PostDto].
  const PostDto({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
  });

  /// Creates a [PostDto] from a JSON map.
  factory PostDto.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final userId = json['userId'];
    final title = json['title'];
    final body = json['body'];

    if (id is! int ||
        userId is! int ||
        title is! String ||
        body is! String) {
      throw const FormatException('Invalid post JSON');
    }

    return PostDto(
      id: id,
      userId: userId,
      title: title,
      body: body,
    );
  }

  /// Unique post identifier.
  final int id;

  /// Author user identifier.
  final int userId;

  /// Post title.
  final String title;

  /// Post body content.
  final String body;

  @override
  List<Object?> get props => [id, userId, title, body];
}
