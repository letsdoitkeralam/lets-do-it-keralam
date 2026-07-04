abstract class WarningEvent {}

class ShowWarning extends WarningEvent {
  final String message;
  ShowWarning(this.message);
}

class ShowRemoval extends WarningEvent {
  final String message;
  ShowRemoval(this.message);
}

class ClearWarning extends WarningEvent {}

class DismissWarning extends WarningEvent {}
