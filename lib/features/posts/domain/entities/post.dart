import 'package:equatable/equatable.dart';

/// Domain entity representing a post.
final class Post extends Equatable {
  /// Creates a [Post].
  const Post({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.isLiked = false,
  });

  /// Unique post identifier.
  final int id;

  /// Author user identifier.
  final int userId;

  /// Post title.
  final String title;

  /// Post body content.
  final String body;

  /// In-memory like state (not persisted remotely).
  final bool isLiked;

  /// Returns a copy with the given fields replaced.
  Post copyWith({
    int? id,
    int? userId,
    String? title,
    String? body,
    bool? isLiked,
  }) {
    return Post(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      isLiked: isLiked ?? this.isLiked,
    );
  }

  @override
  List<Object?> get props => [id, userId, title, body, isLiked];
}
