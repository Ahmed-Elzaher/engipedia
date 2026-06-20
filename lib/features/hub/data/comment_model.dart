class CommentModel {
  CommentModel({
    required this.userId,
    required this.userName,
    required this.comment,
    required this.createdAt,
  });

  factory CommentModel.fromJson(Map<String, dynamic> json) => CommentModel(
        userId: json['user']?['_id'] ?? json['user'] ?? '',
        userName: json['name'] ?? json['user']?['name'] ?? 'Unknown',
        comment: json['text'] ?? '',
        createdAt: json['date'] ?? '',
      );
  final String userId;
  final String userName;
  final String comment;
  final String createdAt;

  Map<String, dynamic> toJson() => {
        'comment': comment,
      };
}
