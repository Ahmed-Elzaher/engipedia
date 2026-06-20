import '../../../../core/networking/api_service.dart';
import 'model/enrolled_course_model.dart';
import 'model/subject_model.dart';

class CoursesRepo {
  const CoursesRepo(this._apiService);

  final ApiService _apiService;

  Future<List<SubjectModel>> getSubjects() async {
    try {
      final response = await _apiService.getSubjects();

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> coursesData = response['data'] as List<dynamic>;
        return coursesData
            .map((course) =>
                SubjectModel.fromJson(course as Map<String, dynamic>))
            .toList();
      }
      throw Exception(response['error'] ?? 'Failed to fetch subjects');
    } catch (e) {
      rethrow;
    }
  }

  Future<SubjectModel> getSubject(String subjectId) async {
    try {
      final response = await _apiService.getSubject(subjectId);

      if (response['success'] == true && response['data'] != null) {
        return SubjectModel.fromJson(response['data'] as Map<String, dynamic>);
      }
      throw Exception(response['error'] ?? 'Failed to fetch subject');
    } catch (e) {
      rethrow;
    }
  }

  Future<void> enrollCourse(String courseId) async {
    try {
      final response = await _apiService.enrollCourse(courseId);

      if (response['success'] != true) {
        throw Exception(response['error'] ?? 'Failed to enroll in course');
      }
    } catch (e) {
      rethrow;
    }
  }

  Future<List<EnrolledCourseModel>> getEnrolledCourses() async {
    try {
      final response = await _apiService.getEnrolledCourses();

      if (response['success'] == true && response['data'] != null) {
        final List<dynamic> enrolledData = response['data'] as List<dynamic>;
        return enrolledData
            .map((course) =>
                EnrolledCourseModel.fromJson(course as Map<String, dynamic>))
            .toList();
      }
      throw Exception(response['error'] ?? 'Failed to fetch enrolled courses');
    } catch (e) {
      rethrow;
    }
  }
}
