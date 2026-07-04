class SendNotificationState {
  final bool isSending;
  final bool isSuccess;
  final String? errorMessage;
  final String? pendingTitle;
  final String? pendingBody;

  SendNotificationState({
    this.isSending = false,
    this.isSuccess = false,
    this.errorMessage,
    this.pendingTitle,
    this.pendingBody,
  });

  SendNotificationState copyWith({
    bool? isSending,
    bool? isSuccess,
    String? Function()? errorMessage,
    String? Function()? pendingTitle,
    String? Function()? pendingBody,
  }) {
    return SendNotificationState(
      isSending: isSending ?? this.isSending,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      pendingTitle: pendingTitle != null ? pendingTitle() : this.pendingTitle,
      pendingBody: pendingBody != null ? pendingBody() : this.pendingBody,
    );
  }
}
