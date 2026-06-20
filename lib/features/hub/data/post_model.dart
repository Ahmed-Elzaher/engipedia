import 'comment_model.dart';

class PostModel {
  PostModel({
    required this.id,
    required this.title,
    required this.content,
    required this.authorId,
    required this.authorName,
    required this.likes,
    required this.comments,
    required this.createdAt,
    this.imageUrl,
  });

  factory PostModel.fromJson(Map<String, dynamic> json) {
    final List<CommentModel> comments = [];
    if (json['comments'] != null) {
      for (var comment in (json['comments'] as List<dynamic>)) {
        comments.add(CommentModel.fromJson(comment as Map<String, dynamic>));
      }
    }

    return PostModel(
      id: json['_id'] ?? '',
      title: json['title'] ?? '',
      content: json['content'] ?? '',
      imageUrl: json['image'],
      authorId: json['user']?['_id'] ?? '',
      authorName: json['user']?['name'] ?? 'Unknown',
      likes: (json['likes'] as List?)?.length ?? 0,
      comments: comments,
      createdAt: json['createdAt'] ?? '',
    );
  }
  final String id;
  final String title;
  final String content;
  final String? imageUrl;
  final String authorId;
  final String authorName;
  final int likes;
  final List<CommentModel> comments;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        '_id': id,
        'title': title,
        'content': content,
        'image': imageUrl,
        'author': authorId,
        'likes': likes,
        'comments': comments.map((c) => c.toJson()).toList(),
        'createdAt': createdAt,
      };
}
