part of 'sessions_list_providers.dart';

class SessionsListNotifier extends AsyncNotifier<SessionListState> {
  String? _slotFilter;

  @override
  Future<SessionListState> build() async {
    return _load();
  }

  Future<void> load() async {
    state = const AsyncData(SessionListLoading());
    state = await AsyncValue.guard(_load);
  }

  Future<void> setSlotFilter(String? slot) async {
    _slotFilter = slot;
    await load();
  }

  Future<SessionListState> _load() async {
    final period = await ref.read(activeExamPeriodProvider.future);
    if (period == null) {
      return const SessionListLoaded(sessions: [], examPeriodId: '');
    }
    final repo = ref.read(sessionRepositoryProvider);
    var sessions = await repo.getAllForPeriod(period.id);
    if (_slotFilter != null) {
      sessions = sessions.where((s) => s.slot == _slotFilter).toList();
    }
    return SessionListLoaded(
      sessions: sessions,
      examPeriodId: period.id,
      slotFilter: _slotFilter,
    );
  }
}
