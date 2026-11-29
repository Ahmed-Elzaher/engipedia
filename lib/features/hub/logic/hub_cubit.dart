import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/hub_repo.dart';
import 'hub_state.dart';

class HubCubit extends Cubit<HubState> {
  HubCubit(this._hubRepo) : super(HubInitial());

  final HubRepo _hubRepo;

  Future<void> getPosts() async {
    emit(HubLoading());
    try {
      final posts = await _hubRepo.getPosts();
      emit(PostsLoaded(posts));
    } catch (e) {
      emit(HubError(e.toString()));
    }
  }

  Future<void> createPost(String title, String content,
      {Uint8List? imageBytes, String? imageName}) async {
    emit(HubLoading());
    try {
      final post = await _hubRepo.createPost(title, content,
          imageBytes: imageBytes, imageName: imageName);
      emit(PostCreatedSuccessfully(post));
    } catch (e) {
      emit(HubError(e.toString()));
    }
  }

  Future<void> likePost(String postId) async {
    try {
      await _hubRepo.likePost(postId);
      emit(PostLiked());
    } catch (e) {
      emit(HubError(e.toString()));
    }
  }

  Future<void> commentPost(String postId, String comment) async {
    try {
      final result = await _hubRepo.commentPost(postId, comment);
      emit(CommentedSuccessfully(result));
    } catch (e) {
      emit(HubError(e.toString()));
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      await _hubRepo.deletePost(postId);
      emit(PostDeleted());
    } catch (e) {
      emit(HubError(e.toString()));
    }
  }

  Future<void> getUserPosts(String userId) async {
    emit(HubLoading());
    try {
      final posts = await _hubRepo.getUserPosts(userId);
      emit(PostsLoaded(posts));
    } catch (e) {
      emit(HubError(e.toString()));
    }
  }
}
