part of 'venues_providers.dart';

class VenuesNotifier extends AsyncNotifier<VenueState> {
  @override
  Future<VenueState> build() async {
    return _loadedState();
  }

  Future<void> load() async {
    state = const AsyncData(VenueLoading());
    state = await AsyncValue.guard(_loadedState);
  }

  Future<void> add(String name, String? block, String campus) async {
    final repository = ref.read(venueRepositoryProvider);
    final venue = Venue(
      id: const Uuid().v4(),
      name: toTitleCase(name),
      block: block?.trim().isEmpty == true ? null : block?.trim(),
      campus: campus,
      isActive: true,
      createdAt: DateTime.now(),
    );
    await repository.create(venue);
    await load();
  }

  Future<void> archive(String id) async {
    await ref.read(venueRepositoryProvider).archive(id);
    await load();
  }

  Future<VenueState> _loadedState() async {
    final repository = ref.read(venueRepositoryProvider);
    final grouped = await repository.getGrouped();
    final main = grouped.where((v) => v.campus == mainCampus).toList();
    final abeka = grouped.where((v) => v.campus == abekaCampus).toList();
    return VenueLoaded(mainCampusVenues: main, abekaCampusVenues: abeka);
  }
}
