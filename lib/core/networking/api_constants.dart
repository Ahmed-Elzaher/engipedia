class ApiConstants {
  // الرابط الأساسي للسيرفر (تم التعديل للرابط المحلي عبر Wi-Fi باستخدام IP المضيف)
  // Override at build time: flutter build web --dart-define=API_BASE_URL=https://your-api.example.com
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.10:5000',
  );

  // ==================== Auth Endpoints ====================
  static const String login = '/api/auth/login';
  static const String signUp = '/api/auth/register';
  static const String logout = '/api/auth/logout';
  static const String getMe = '/api/auth/me';
  static const String updateDetails = '/api/auth/updatedetails';
  static const String updatePassword = '/api/auth/updatepassword';
  static const String forgotPassword = '/api/auth/forgotpassword';
  static const String resetPassword = '/api/auth/resetpassword';
  static const String socialLogin = '/api/auth/social';

  // ==================== Subjects (Courses) Endpoints ====================
  static const String subjects = '/api/subjects';
  static const String enrolledCourses = '/api/subjects/enrolled';
  static const String enrollCourse = '/api/subjects';

  // ==================== Lectures Endpoints ====================
  static const String lectures = '/api/lectures';

  // ==================== Student Progress Endpoints ====================
  static const String studentStats = '/api/student/stats';
  static const String logStudyTime = '/api/student/log-time';
  static const String updateProgress = '/api/student/course';

  // ==================== Community Endpoints ====================
  static const String community = '/api/community';
  static const String communityUserPosts = '/api/community/user';
  static const String likePost = '/api/community/like';
  static const String commentPost = '/api/community/comment';
}

class ApiErrors {
  static const String badRequestError = 'badRequestError';
  static const String noContent = 'noContent';
  static const String forbiddenError = 'forbiddenError';
  static const String unauthorizedError = 'unauthorizedError';
  static const String notFoundError = 'notFoundError';
  static const String conflictError = 'conflictError';
  static const String internalServerError = 'internalServerError';
  static const String unknownError = 'unknownError';
  static const String timeoutError = 'timeoutError';
  static const String defaultError = 'defaultError';
  static const String cacheError = 'cacheError';
  static const String noInternetError = 'noInternetError';
}
