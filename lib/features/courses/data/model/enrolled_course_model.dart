class EnrolledCourseModel {
  EnrolledCourseModel({
    required this.id,
    required this.courseId,
    required this.courseName,
    required this.progress,
    required this.completed,
    required this.enrolledAt,
  });

  factory EnrolledCourseModel.fromJson(Map<String, dynamic> json) =>
      EnrolledCourseModel(
        id: json['_id'] ?? '',
        courseId: json['course']?['_id'] ?? '',
        courseName: json['course']?['name'] ?? '',
        progress: json['progress'] ?? 0,
        completed: json['completed'] ?? false,
        enrolledAt: json['enrolledAt'] ?? '',
      );
  final String id;
  final String courseId;
  final String courseName;
  final int progress;
  final bool completed;
  final String enrolledAt;

  Map<String, dynamic> toJson() => {
        '_id': id,
        'course': courseId,
        'progress': progress,
        'completed': completed,
        'enrolledAt': enrolledAt,
      };
}
