import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:invigil_app/features/invigilators/presentation/invigilators_providers.dart';
import 'package:invigil_app/features/sessions/domain/session_detail_state.dart';
import 'package:invigil_app/features/sessions/presentation/sessions_repository_providers.dart';
import 'package:invigil_app/features/venues/presentation/venues_providers.dart';

part 'session_detail_notifier.dart';

final sessionDetailProvider = AsyncNotifierProvider.family<
    SessionDetailNotifier,
    SessionDetailState,
    String>(SessionDetailNotifier.new);
