import 'student_progress_model.dart';

abstract class ProgressState {}

class ProgressInitial extends ProgressState {}

class ProgressLoading extends ProgressState {}

class StatsLoaded extends ProgressState {
  StatsLoaded(this.stats);
  final StudentProgressModel stats;
}

class StudyTimeLogged extends ProgressState {}

class ProgressUpdated extends ProgressState {}

class ProgressError extends ProgressState {
  ProgressError(this.message);
  final String message;
}
