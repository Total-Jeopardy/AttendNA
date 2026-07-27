part of 'session_detail_providers.dart';

class SessionDetailNotifier extends AsyncNotifier<SessionDetailState> {
  SessionDetailNotifier(this._sessionId);

  final String _sessionId;

  @override
  Future<SessionDetailState> build() async {
    return _load(_sessionId);
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _load(_sessionId));
  }

  Future<SessionDetailState> _load(String sessionId) async {
    final sessionRepo = ref.read(sessionRepositoryProvider);
    final auditRepo = ref.read(auditLogRepositoryProvider);
    final venueRepo = ref.read(venueRepositoryProvider);
    final invRepo = ref.read(invigilatorRepositoryProvider);

    final session = await sessionRepo.getById(sessionId);
    if (session == null) {
      throw StateError('Session not found');
    }
    final venue = await venueRepo.getById(session.venueId);
    final venueName = venue?.name ?? 'Unknown venue';

    final records = await sessionRepo.getForSession(sessionId);
    final rows = <SessionPresentRow>[];
    for (final r in records) {
      final inv = await invRepo.getById(r.invigilatorId);
      if (inv != null) {
        rows.add(SessionPresentRow(record: r, invigilator: inv));
      }
    }

    final auditLogs = await auditRepo.getForSession(sessionId);

    return SessionDetailState(
      session: session,
      venueName: venueName,
      presentRows: rows,
      auditLogs: auditLogs,
    );
  }
}
