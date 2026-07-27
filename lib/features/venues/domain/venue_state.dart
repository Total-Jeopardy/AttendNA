import 'package:invigil_app/features/venues/data/venue_model.dart';

sealed class VenueState {
  const VenueState();
}

final class VenueInitial extends VenueState {
  const VenueInitial();
}

final class VenueLoading extends VenueState {
  const VenueLoading();
}

final class VenueLoaded extends VenueState {
  const VenueLoaded({
    required this.mainCampusVenues,
    required this.abekaCampusVenues,
  });

  final List<Venue> mainCampusVenues;
  final List<Venue> abekaCampusVenues;
}

final class VenueError extends VenueState {
  const VenueError(this.message);

  final String message;
}
