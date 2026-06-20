import 'package:flutter_bloc/flutter_bloc.dart';

import 'progress_repo.dart';
import 'progress_state.dart';

class ProgressCubit extends Cubit<ProgressState> {
  ProgressCubit(this._progressRepo) : super(ProgressInitial());

  final ProgressRepo _progressRepo;

  Future<void> getStudentStats() async {
    emit(ProgressLoading());
    try {
      final stats = await _progressRepo.getStudentStats();
      emit(StatsLoaded(stats));
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }

  Future<void> logStudyTime(int minutes, String courseId) async {
    emit(ProgressLoading());
    try {
      await _progressRepo.logStudyTime(minutes, courseId);
      emit(StudyTimeLogged());
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }

  Future<void> updateCourseProgress(String courseId, int progress) async {
    emit(ProgressLoading());
    try {
      await _progressRepo.updateCourseProgress(courseId, progress);
      emit(ProgressUpdated());
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }
}
