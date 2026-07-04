class NetworkState {
  final bool isConnected;
  final bool isChecking;
  final bool showStillOfflineSnackbar;

  NetworkState({
    this.isConnected = true,
    this.isChecking = false,
    this.showStillOfflineSnackbar = false,
  });

  NetworkState copyWith({
    bool? isConnected,
    bool? isChecking,
    bool? showStillOfflineSnackbar,
  }) {
    return NetworkState(
      isConnected: isConnected ?? this.isConnected,
      isChecking: isChecking ?? this.isChecking,
      showStillOfflineSnackbar:
          showStillOfflineSnackbar ?? this.showStillOfflineSnackbar,
    );
  }
}
