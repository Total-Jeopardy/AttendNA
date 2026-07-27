part of 'invigilators_providers.dart';

class InvigilatorsNotifier extends AsyncNotifier<InvigilatorState> {
  @override
  Future<InvigilatorState> build() async {
    return _loadedState();
  }

  Future<void> load() async {
    state = const AsyncData(InvigilatorLoading());
    state = await AsyncValue.guard(_loadedState);
  }

  Future<void> search(String query) async {
    state = const AsyncData(InvigilatorLoading());
    state = await AsyncValue.guard(() => _loadedState(searchQuery: query));
  }

  Future<void> add(
    String fullName,
    String designation,
    String designationGroup,
    String? faculty,
  ) async {
    final invigilator = Invigilator(
      id: const Uuid().v4(),
      fullName: toTitleCase(fullName),
      designation: designation.trim(),
      designationGroup: designationGroup,
      faculty: _nullableTrim(faculty),
      biometricId: null,
      isActive: true,
      createdAt: DateTime.now(),
    );

    await ref.read(invigilatorRepositoryProvider).create(invigilator);
    await load();
  }

  Future<void> updateInvigilator(Invigilator updated) async {
    final normalized = updated.copyWith(
      fullName: toTitleCase(updated.fullName),
    );
    await ref.read(invigilatorRepositoryProvider).update(normalized);
    ref.invalidate(invigilatorByIdProvider(updated.id));
    await load();
  }

  Future<void> softDelete(String id) async {
    await ref.read(invigilatorRepositoryProvider).softDelete(id);
    ref.invalidate(invigilatorByIdProvider(id));
    await load();
  }

  Future<InvigilatorState> _loadedState({String searchQuery = ''}) async {
    final repository = ref.read(invigilatorRepositoryProvider);
    final invigilators = searchQuery.trim().isEmpty
        ? await repository.getAll()
        : await repository.search(searchQuery);

    return InvigilatorLoaded(
      seniors: _filterByGroup(invigilators, seniorMemberGroup),
      assistants: _filterByGroup(invigilators, invigilationAssistantGroup),
      supportStaff: _filterByGroup(invigilators, supportStaffGroup),
      searchQuery: searchQuery,
    );
  }

  List<Invigilator> _filterByGroup(
    List<Invigilator> invigilators,
    String group,
  ) {
    return invigilators
        .where((invigilator) => invigilator.designationGroup == group)
        .toList(growable: false);
  }

  String? _nullableTrim(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) {
      return null;
    }
    return trimmed;
  }
}
