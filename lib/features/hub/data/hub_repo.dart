import 'dart:typed_data';

import 'package:dio/dio.dart' as dio;

import '../../../../core/networking/api_service.dart';
import 'comment_model.dart';
import 'post_model.dart';

class HubRepo {
  const HubRepo(this._apiService);

  final ApiService _apiService;

  Future<List<PostModel>> getPosts() async {
    try {
      final response = await _apiService.getPosts();

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> postsData = response['data'] as List<dynamic>;
        return postsData
            .map((post) => PostModel.fromJson(post as Map<String, dynamic>))
            .toList();
      }
      throw Exception(response['error'] ?? 'Failed to fetch posts');
    } catch (e) {
      rethrow;
    }
  }

  Future<PostModel> createPost(String title, String content,
      {Uint8List? imageBytes, String? imageName}) async {
    try {
      dynamic postData;

      if (imageBytes != null) {
        postData = dio.FormData.fromMap({
          'title': title,
          'content': content,
          'image': dio.MultipartFile.fromBytes(
            imageBytes,
            filename: imageName ?? 'post-image',
          ),
        });
      } else {
        postData = {
          'title': title,
          'content': content,
        };
      }

      final response = await _apiService.createPost(postData);

      if (response['success'] == true && response['data'] != null) {
        return PostModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw Exception(response['error'] ?? 'Failed to create post');
    } catch (e) {
      rethrow;
    }
  }

  Future<PostModel> likePost(String postId) async {
    try {
      final response = await _apiService.likePost(postId);

      if (response['success'] == true && response['data'] != null) {
        return PostModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw Exception(response['error'] ?? 'Failed to like post');
    } catch (e) {
      rethrow;
    }
  }

  Future<CommentModel> commentPost(String postId, String comment) async {
    try {
      final response = await _apiService.commentPost(postId, comment);

      if (response['success'] == true && response['data'] != null) {
        return CommentModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw Exception(response['error'] ?? 'Failed to post comment');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> deletePost(String postId) async {
    try {
      final response = await _apiService.deletePost(postId);

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'Failed to delete post');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<PostModel>> getUserPosts(String userId) async {
    try {
      final response = await _apiService.getUserPosts(userId);

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> postsData = response['data'] as List<dynamic>;
        return postsData
            .map((post) => PostModel.fromJson(post as Map<String, dynamic>))
            .toList();
      }
      throw Exception(response['error'] ?? 'Failed to fetch user posts');
    } catch (e) {
      rethrow;
    }
  }
}
