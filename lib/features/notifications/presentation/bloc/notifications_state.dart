class NotificationsState {
  final List<Map<String, dynamic>> notifications;
  final Set<String> localReadIds;
  final bool isLoading;

  NotificationsState({
    this.notifications = const [],
    this.localReadIds = const {},
    this.isLoading = false,
  });

  NotificationsState copyWith({
    List<Map<String, dynamic>>? notifications,
    Set<String>? localReadIds,
    bool? isLoading,
  }) {
    return NotificationsState(
      notifications: notifications ?? this.notifications,
      localReadIds: localReadIds ?? this.localReadIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}
