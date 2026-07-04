class RegisteredLocationsListState {
  final String searchQuery;
  final int visibleCount;

  RegisteredLocationsListState({
    this.searchQuery = "",
    this.visibleCount = 15,
  });

  RegisteredLocationsListState copyWith({
    String? searchQuery,
    int? visibleCount,
  }) {
    return RegisteredLocationsListState(
      searchQuery: searchQuery ?? this.searchQuery,
      visibleCount: visibleCount ?? this.visibleCount,
    );
  }
}
