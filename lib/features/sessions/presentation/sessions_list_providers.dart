import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/features/exam_periods/presentation/exam_periods_providers.dart';
import 'package:invigil_app/features/sessions/domain/session_state.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_repository_providers.dart';

part 'sessions_list_notifier.dart';

final sessionsListProvider =
    AsyncNotifierProvider<SessionsListNotifier, SessionListState>(
      SessionsListNotifier.new,
    );
