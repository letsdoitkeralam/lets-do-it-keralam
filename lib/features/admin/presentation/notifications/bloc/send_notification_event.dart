abstract class SendNotificationEvent {}

class SubmitBroadcastNotification extends SendNotificationEvent {
  final String title;
  final String body;
  SubmitBroadcastNotification({required this.title, required this.body});
}

class ClearSendNotificationStatus extends SendNotificationEvent {}
