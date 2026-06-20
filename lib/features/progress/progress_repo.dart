import '../../core/networking/api_service.dart';
import 'student_progress_model.dart';

class ProgressRepo {
  const ProgressRepo(this._apiService);

  final ApiService _apiService;

  Future<StudentProgressModel> getStudentStats() async {
    try {
      final response = await _apiService.getStudentStats();

      if (response['success'] == true && response['data'] != null) {
        return StudentProgressModel.fromJson(
            response['data'] as Map<String, dynamic>);
      }
      throw Exception(response['error'] ?? 'Failed to fetch stats');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logStudyTime(int minutes, String courseId) async {
    try {
      final response = await _apiService.logStudyTime(minutes, courseId);

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'Failed to log study time');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<void> updateCourseProgress(String courseId, int progress) async {
    try {
      final response =
          await _apiService.updateCourseProgress(courseId, progress);

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'Failed to update progress');
      }
    } catch (e) {
      rethrow;
    }
  }
}
