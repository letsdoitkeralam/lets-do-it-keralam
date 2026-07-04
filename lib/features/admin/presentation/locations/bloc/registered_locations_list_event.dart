abstract class RegisteredLocationsListEvent {}

class UpdateListSearchQuery extends RegisteredLocationsListEvent {
  final String query;
  UpdateListSearchQuery(this.query);
}

class LoadMoreLocations extends RegisteredLocationsListEvent {}

class ResetVisibleCount extends RegisteredLocationsListEvent {}
