import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/courses/data/model/subject_model.dart';

class RecentCoursesManager {
  static const String _recentCoursesKey = 'recent_courses';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  Future<void> saveRecentCourse(SubjectModel course) async {
    final courses = getRecentCourses();

    // Remove if already exists to move it to the front
    courses.removeWhere((c) => c.id == course.id);

    // Add to the front
    courses.insert(0, course);

    // Keep only the most recent 10 courses
    if (courses.length > 10) {
      courses.removeLast();
    }

    final encodedList = courses.map((c) => jsonEncode(c.toJson())).toList();
    await _prefs.setStringList(_recentCoursesKey, encodedList);
  }

  List<SubjectModel> getRecentCourses() {
    final List<String>? encodedList = _prefs.getStringList(_recentCoursesKey);
    if (encodedList == null) {
      return [];
    }

    return encodedList
        .map((str) {
          try {
            return SubjectModel.fromJson(jsonDecode(str));
          } catch (e) {
            return null;
          }
        })
        .whereType<SubjectModel>()
        .toList();
  }
}
