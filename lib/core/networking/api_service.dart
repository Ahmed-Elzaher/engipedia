import 'package:dio/dio.dart';
import 'package:engipedia/features/sign_in/data/model/sign_in_request_body.dart';
import 'api_constants.dart';

class ApiService {
  ApiService(this._dio);
  final Dio _dio;

  // ==================== Auth Endpoints ====================

  Future<dynamic> login(SignInRequestBody signInRequestBody) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.login}',
        data: signInRequestBody.toJson(),
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error connecting to server');
    } catch (e) {
      throw Exception('Unexpected error: $e');
    }
  }

  Future<dynamic> signUp(dynamic signUpRequestBody) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.signUp}',
        data: signUpRequestBody.toJson(),
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error creating account');
    }
  }

  Future<dynamic> logout() async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.logout}',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error logging out');
    }
  }

  Future<dynamic> getMe() async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.getMe}',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching user profile');
    }
  }

  Future<dynamic> updateDetails(Map<String, dynamic> details) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.updateDetails}',
        data: details,
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error updating user details');
    }
  }

  Future<dynamic> updatePassword(Map<String, dynamic> passwords) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.updatePassword}',
        data: passwords,
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error updating password');
    }
  }

  Future<dynamic> forgotPassword(String email) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.forgotPassword}',
        data: {'email': email},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error sending password reset email');
    }
  }

  Future<dynamic> resetPassword(String resetToken, String newPassword) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.resetPassword}/$resetToken',
        data: {'password': newPassword},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error resetting password');
    }
  }

  Future<dynamic> socialLogin(String token, String provider) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.socialLogin}',
        data: {'token': token, 'provider': provider},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error with social login');
    }
  }

  Future<dynamic> loginWithGoogle(String token) async =>
      socialLogin(token, 'google');

  Future<dynamic> loginWithFacebook(String token) async =>
      socialLogin(token, 'facebook');

  // ==================== Subjects (Courses) Endpoints ====================

  Future<dynamic> getSubjects() async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.subjects}',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching subjects');
    }
  }

  Future<dynamic> getSubject(String subjectId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.subjects}/$subjectId',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching subject');
    }
  }

  Future<dynamic> enrollCourse(String subjectId) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.enrollCourse}/$subjectId/enroll',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error enrolling in course');
    }
  }

  Future<dynamic> getEnrolledCourses() async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.enrolledCourses}',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching enrolled courses');
    }
  }

  // ==================== Lectures Endpoints ====================

  Future<dynamic> getLectures({String? subjectId}) async {
    try {
      String endpoint = '${ApiConstants.apiBaseUrl}${ApiConstants.lectures}';
      if (subjectId != null) {
        endpoint =
            '${ApiConstants.apiBaseUrl}${ApiConstants.subjects}/$subjectId/lectures';
      }
      final response = await _dio.get(endpoint);
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching lectures');
    }
  }

  // ==================== Student Progress Endpoints ====================

  Future<dynamic> getStudentStats() async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.studentStats}',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching student stats');
    }
  }

  Future<dynamic> logStudyTime(int minutes, String courseId) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.logStudyTime}',
        data: {'minutes': minutes, 'courseId': courseId},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error logging study time');
    }
  }

  Future<dynamic> updateCourseProgress(String courseId, int progress) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.updateProgress}/$courseId/progress',
        data: {'progress': progress},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error updating course progress');
    }
  }

  // ==================== Community Endpoints ====================

  Future<dynamic> getPosts() async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.community}',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching posts');
    }
  }

  Future<dynamic> createPost(dynamic postData) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.community}',
        data: postData,
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error creating post');
    }
  }

  Future<dynamic> getUserPosts(String userId) async {
    try {
      final response = await _dio.get(
        '${ApiConstants.apiBaseUrl}${ApiConstants.communityUserPosts}/$userId',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error fetching user posts');
    }
  }

  Future<dynamic> likePost(String postId) async {
    try {
      final response = await _dio.put(
        '${ApiConstants.apiBaseUrl}${ApiConstants.likePost}/$postId',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error liking post');
    }
  }

  Future<dynamic> commentPost(String postId, String comment) async {
    try {
      final response = await _dio.post(
        '${ApiConstants.apiBaseUrl}${ApiConstants.commentPost}/$postId',
        data: {'content': comment, 'text': comment},
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error posting comment');
    }
  }

  Future<dynamic> deletePost(String postId) async {
    try {
      final response = await _dio.delete(
        '${ApiConstants.apiBaseUrl}${ApiConstants.community}/$postId',
      );
      return response.data;
    } on DioException catch (e) {
      throw Exception(e.message ?? 'Error deleting post');
    }
  }
}
