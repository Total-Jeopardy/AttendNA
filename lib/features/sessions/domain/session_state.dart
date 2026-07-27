import 'package:invigil_app/features/sessions/data/session_model.dart';

sealed class SessionListState {
  const SessionListState();
}

final class SessionListInitial extends SessionListState {
  const SessionListInitial();
}

final class SessionListLoading extends SessionListState {
  const SessionListLoading();
}

final class SessionListLoaded extends SessionListState {
  const SessionListLoaded({
    required this.sessions,
    required this.examPeriodId,
    this.slotFilter,
  });

  final List<Session> sessions;
  final String examPeriodId;

  /// `null` = all; else `morning` | `afternoon` | `evening`
  final String? slotFilter;
}

final class SessionListError extends SessionListState {
  const SessionListError(this.message);

  final String message;
}
