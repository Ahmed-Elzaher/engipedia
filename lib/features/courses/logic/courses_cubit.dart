import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/dependency_injection.dart';
import '../../../../core/utils/recent_courses_manager.dart';
import '../data/courses_repo.dart';
import '../data/model/subject_model.dart';
import 'courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  CoursesCubit(this._coursesRepo) : super(CoursesInitial());

  final CoursesRepo _coursesRepo;
  List<SubjectModel> _allSubjects = [];
  int? _selectedLevel;

  Future<void> getSubjects() async {
    emit(CoursesLoading());
    try {
      _allSubjects = await _coursesRepo.getSubjects();
      _emitFilteredSubjects();
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  void filterByLevel(int? level) {
    if (_selectedLevel == level) {
      _selectedLevel = null; // Deselect
    } else {
      _selectedLevel = level;
    }
    _emitFilteredSubjects();
  }

  void _emitFilteredSubjects() {
    if (_selectedLevel == null) {
      emit(SubjectsLoaded(_allSubjects, _selectedLevel));
    } else {
      final filtered = _allSubjects
          .where((subject) =>
              subject.year == _selectedLevel.toString() ||
              subject.year.contains(_selectedLevel.toString()))
          .toList();
      emit(SubjectsLoaded(filtered, _selectedLevel));
    }
  }

  Future<void> getRecentCourses() async {
    emit(CoursesLoading());
    try {
      final courses = getIt<RecentCoursesManager>().getRecentCourses();
      emit(RecentCoursesLoaded(courses));
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  Future<void> getEnrolledCourses() async {
    emit(CoursesLoading());
    try {
      final courses = await _coursesRepo.getEnrolledCourses();
      emit(EnrolledCoursesLoaded(courses));
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }

  Future<void> enrollCourse(String courseId) async {
    emit(CoursesLoading());
    try {
      await _coursesRepo.enrollCourse(courseId);
      emit(EnrolledSuccessfully());
    } catch (e) {
      emit(CoursesError(e.toString()));
    }
  }
}
