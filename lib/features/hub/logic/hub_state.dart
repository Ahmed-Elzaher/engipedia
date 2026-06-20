import '../data/comment_model.dart';
import '../data/post_model.dart';

abstract class HubState {}

class HubInitial extends HubState {}

class HubLoading extends HubState {}

class PostsLoaded extends HubState {
  PostsLoaded(this.posts);
  final List<PostModel> posts;
}

class PostCreatedSuccessfully extends HubState {
  PostCreatedSuccessfully(this.post);
  final PostModel post;
}

class CommentedSuccessfully extends HubState {
  CommentedSuccessfully(this.comment);
  final CommentModel comment;
}

class PostLiked extends HubState {}

class PostDeleted extends HubState {}

class HubError extends HubState {
  HubError(this.message);
  final String message;
}
