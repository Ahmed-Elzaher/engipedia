import '../data/model/enrolled_course_model.dart';
import '../data/model/subject_model.dart';

abstract class CoursesState {}

class CoursesInitial extends CoursesState {}

class CoursesLoading extends CoursesState {}

class SubjectsLoaded extends CoursesState {
  SubjectsLoaded(this.subjects, [this.selectedLevel]);
  final List<SubjectModel> subjects;
  final int? selectedLevel;
}

class EnrolledCoursesLoaded extends CoursesState {
  EnrolledCoursesLoaded(this.courses);
  final List<EnrolledCourseModel> courses;
}

class RecentCoursesLoaded extends CoursesState {
  RecentCoursesLoaded(this.courses);
  final List<SubjectModel> courses;
}

class EnrolledSuccessfully extends CoursesState {}

class CoursesError extends CoursesState {
  CoursesError(this.message);
  final String message;
}
