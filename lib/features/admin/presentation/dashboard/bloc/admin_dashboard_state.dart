class AdminDashboardState {
  final Map<String, int>? stats;
  final bool isLoadingStats;
  final bool isLoggedOut;
  final String? errorMessage;

  AdminDashboardState({
    this.stats,
    this.isLoadingStats = true,
    this.isLoggedOut = false,
    this.errorMessage,
  });

  AdminDashboardState copyWith({
    Map<String, int>? stats,
    bool? isLoadingStats,
    bool? isLoggedOut,
    String? Function()? errorMessage,
  }) {
    return AdminDashboardState(
      stats: stats ?? this.stats,
      isLoadingStats: isLoadingStats ?? this.isLoadingStats,
      isLoggedOut: isLoggedOut ?? this.isLoggedOut,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
