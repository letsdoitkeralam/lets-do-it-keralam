class WarningState {
  final String? warningMessage;
  final String? removalMessage;
  final bool isShowingDialog;
  final bool isShowingRemovalDialog;

  WarningState({
    this.warningMessage,
    this.removalMessage,
    this.isShowingDialog = false,
    this.isShowingRemovalDialog = false,
  });
}
