class SendNotificationState {
  final bool isSending;
  final bool isSuccess;
  final String? errorMessage;

  SendNotificationState({
    this.isSending = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  SendNotificationState copyWith({
    bool? isSending,
    bool? isSuccess,
    String? Function()? errorMessage,
  }) {
    return SendNotificationState(
      isSending: isSending ?? this.isSending,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
