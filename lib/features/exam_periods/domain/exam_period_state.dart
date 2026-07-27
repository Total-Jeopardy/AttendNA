import 'package:invigil_app/features/exam_periods/data/exam_period_model.dart';

sealed class ExamPeriodState {
  const ExamPeriodState();
}

final class ExamPeriodInitial extends ExamPeriodState {
  const ExamPeriodInitial();
}

final class ExamPeriodLoading extends ExamPeriodState {
  const ExamPeriodLoading();
}

final class ExamPeriodLoaded extends ExamPeriodState {
  const ExamPeriodLoaded({required this.periods, required this.active});

  final List<ExamPeriod> periods;
  final ExamPeriod? active;
}

final class ExamPeriodError extends ExamPeriodState {
  const ExamPeriodError(this.message);

  final String message;
}
