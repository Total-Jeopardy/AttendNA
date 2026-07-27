part of 'take_attendance_providers.dart';

class TakeAttendanceNotifier extends AsyncNotifier<TakeAttendanceState> {
  String _predictSlot() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'morning';
    if (hour < 17) return 'afternoon';
    return 'evening';
  }

  @override
  Future<TakeAttendanceState> build() async {
    final predicted = _predictSlot();
    final invigilators = await ref
        .read(invigilatorRepositoryProvider)
        .getAll();
    return TakeAttendanceState(
      date: DateTime.now(),
      slot: predicted,
      predictedSlot: predicted,
      allInvigilators: invigilators,
      tier1: const [],
      tier2: const [],
      tier3: const [],
      markedIds: {},
      searchQuery: '',
      isSaving: false,
      isSaved: false,
    );
  }

  Future<void> selectVenue(String venueId, String venueName) async {
    final current = state.value;
    if (current == null) return;

    final affinity = await ref
        .read(sessionRepositoryProvider)
        .getAffinityForVenue(venueId);

    final tier1 = <Invigilator>[];
    final tier2 = <Invigilator>[];
    final tier3 = <Invigilator>[];

    for (final inv in current.allInvigilators) {
      final c = affinity[inv.id] ?? 0;
      if (c >= 3) {
        tier1.add(inv);
      } else if (c >= 1) {
        tier2.add(inv);
      } else {
        tier3.add(inv);
      }
    }

    tier1.sort((a, b) {
      final ca = affinity[a.id] ?? 0;
      final cb = affinity[b.id] ?? 0;
      return cb.compareTo(ca);
    });
    tier2.sort((a, b) {
      final ca = affinity[a.id] ?? 0;
      final cb = affinity[b.id] ?? 0;
      return cb.compareTo(ca);
    });
    tier3.sort(
      (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );

    state = AsyncData(
      current.copyWith(
        venueId: venueId,
        venueName: venueName,
        tier1: _filterSearch(tier1, current.searchQuery),
        tier2: _filterSearch(tier2, current.searchQuery),
        tier3: _filterSearch(tier3, current.searchQuery),
        clearError: true,
      ),
    );
  }

  List<Invigilator> _filterSearch(List<Invigilator> list, String q) {
    final t = q.trim().toLowerCase();
    if (t.isEmpty) return list;
    return list
        .where((i) => i.fullName.toLowerCase().contains(t))
        .toList(growable: false);
  }

  void setDate(DateTime date) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(date: date));
  }

  void setSlot(String slot) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData(current.copyWith(slot: slot));
  }

  void toggleMark(String invigilatorId) {
    final current = state.value;
    if (current == null) return;
    final next = Set<String>.from(current.markedIds);
    if (next.contains(invigilatorId)) {
      next.remove(invigilatorId);
    } else {
      next.add(invigilatorId);
    }
    state = AsyncData(current.copyWith(markedIds: next));
    HapticFeedback.lightImpact();
  }

  void markAllTier1() {
    final current = state.value;
    if (current == null) return;
    final next = Set<String>.from(current.markedIds);
    for (final inv in current.tier1) {
      next.add(inv.id);
    }
    state = AsyncData(current.copyWith(markedIds: next));
    HapticFeedback.lightImpact();
  }

  void search(String query) {
    final current = state.value;
    if (current == null) return;
    if (current.venueId == null) {
      state = AsyncData(current.copyWith(searchQuery: query));
      return;
    }

    unawaited(_rebuildTiersWithSearch(current, query));
  }

  Future<void> _rebuildTiersWithSearch(
    TakeAttendanceState current,
    String query,
  ) async {
    final affinity = await ref
        .read(sessionRepositoryProvider)
        .getAffinityForVenue(current.venueId!);

    final tier1 = <Invigilator>[];
    final tier2 = <Invigilator>[];
    final tier3 = <Invigilator>[];

    for (final inv in current.allInvigilators) {
      final c = affinity[inv.id] ?? 0;
      if (c >= 3) {
        tier1.add(inv);
      } else if (c >= 1) {
        tier2.add(inv);
      } else {
        tier3.add(inv);
      }
    }

    tier1.sort((a, b) {
      final ca = affinity[a.id] ?? 0;
      final cb = affinity[b.id] ?? 0;
      return cb.compareTo(ca);
    });
    tier2.sort((a, b) {
      final ca = affinity[a.id] ?? 0;
      final cb = affinity[b.id] ?? 0;
      return cb.compareTo(ca);
    });
    tier3.sort(
      (a, b) => a.fullName.toLowerCase().compareTo(b.fullName.toLowerCase()),
    );

    state = AsyncData(
      current.copyWith(
        searchQuery: query,
        tier1: _filterSearch(tier1, query),
        tier2: _filterSearch(tier2, query),
        tier3: _filterSearch(tier3, query),
      ),
    );
  }

  Future<void> saveSession(String examPeriodId) async {
    final current = state.value;
    if (current == null ||
        current.venueId == null ||
        current.markedIds.isEmpty) {
      return;
    }

    state = AsyncData(
      current.copyWith(isSaving: true, clearError: true, clearSavedSessionId: true),
    );

    try {
      final deviceId = await ref.read(deviceIdProvider.future);
      final sessionRepo = ref.read(sessionRepositoryProvider);
      final sessionId = await sessionRepo.openSession(
        examPeriodId: examPeriodId,
        venueId: current.venueId!,
        date: current.date,
        slot: current.slot,
        deviceId: deviceId,
      );
      await sessionRepo.saveSession(
        sessionId: sessionId,
        markedInvigilatorIds: current.markedIds.toList(growable: false),
        deviceId: deviceId,
      );

      final updated = state.value;
      if (updated != null) {
        state = AsyncData(
          updated.copyWith(
            isSaving: false,
            isSaved: true,
            savedSessionId: sessionId,
          ),
        );
        HapticFeedback.mediumImpact();
      }
    } catch (e, _) {
      final updated = state.value;
      if (updated != null) {
        state = AsyncData(
          updated.copyWith(
            isSaving: false,
            error: e.toString(),
          ),
        );
      }
    }
  }
}
