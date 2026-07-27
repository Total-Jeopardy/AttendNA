part of 'exam_periods_providers.dart';

class ExamPeriodsNotifier extends AsyncNotifier<ExamPeriodState> {
  @override
  Future<ExamPeriodState> build() async {
    return _loadedState();
  }

  Future<void> load() async {
    state = const AsyncData(ExamPeriodLoading());
    state = await AsyncValue.guard(_loadedState);
  }

  Future<void> create(
    String academicYear,
    String semester,
    DateTime start,
    DateTime end,
  ) async {
    final repository = ref.read(examPeriodRepositoryProvider);
    final active = await repository.getActive();
    final period = ExamPeriod(
      id: const Uuid().v4(),
      name: '$academicYear $semester',
      academicYear: academicYear,
      semester: semester,
      startDate: start,
      endDate: end,
      status: active == null ? 'active' : 'archived',
      createdAt: DateTime.now(),
    );

    await repository.create(period);
    await load();
  }

  Future<void> setActive(String id) async {
    await ref.read(examPeriodRepositoryProvider).setActive(id);
    await load();
  }

  Future<void> archive(String id) async {
    await ref.read(examPeriodRepositoryProvider).archive(id);
    await load();
  }

  Future<ExamPeriodState> _loadedState() async {
    final repository = ref.read(examPeriodRepositoryProvider);
    final periods = await repository.getAll();
    final active = await repository.getActive();
    return ExamPeriodLoaded(periods: periods, active: active);
  }
}
