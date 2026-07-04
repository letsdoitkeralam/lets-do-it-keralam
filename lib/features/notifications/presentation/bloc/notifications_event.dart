abstract class NotificationsEvent {}

class LoadNotifications extends NotificationsEvent {}

class UpdateNotificationsList extends NotificationsEvent {
  final List<Map<String, dynamic>> notifications;
  UpdateNotificationsList(this.notifications);
}

class MarkNotificationAsRead extends NotificationsEvent {
  final String docId;
  MarkNotificationAsRead(this.docId);
}

class MarkAllNotificationsAsRead extends NotificationsEvent {
  final List<String> docIds;
  MarkAllNotificationsAsRead(this.docIds);
}
