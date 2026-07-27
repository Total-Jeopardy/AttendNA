import 'package:invigil_app/features/invigilators/data/invigilator_model.dart';

sealed class InvigilatorState {
  const InvigilatorState();
}

final class InvigilatorInitial extends InvigilatorState {
  const InvigilatorInitial();
}

final class InvigilatorLoading extends InvigilatorState {
  const InvigilatorLoading();
}

final class InvigilatorLoaded extends InvigilatorState {
  const InvigilatorLoaded({
    required this.seniors,
    required this.assistants,
    required this.supportStaff,
    required this.searchQuery,
  });

  final List<Invigilator> seniors;
  final List<Invigilator> assistants;
  final List<Invigilator> supportStaff;
  final String searchQuery;

  int get totalCount =>
      seniors.length + assistants.length + supportStaff.length;
}

final class InvigilatorError extends InvigilatorState {
  const InvigilatorError(this.message);

  final String message;
}
