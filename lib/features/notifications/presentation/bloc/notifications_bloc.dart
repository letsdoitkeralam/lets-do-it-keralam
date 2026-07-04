import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../admin/data/services/admin_service.dart';
import 'notifications_event.dart';
import 'notifications_state.dart';

class NotificationsBloc extends Bloc<NotificationsEvent, NotificationsState> {
  StreamSubscription? _notificationsSubscription;

  NotificationsBloc() : super(NotificationsState()) {
    on<LoadNotifications>((event, emit) {
      emit(state.copyWith(isLoading: true));
      _notificationsSubscription?.cancel();
      _notificationsSubscription = AdminService.instance
          .getBroadcastNotificationsStream()
          .listen((notifications) {
        add(UpdateNotificationsList(notifications));
      });
    });

    on<UpdateNotificationsList>((event, emit) {
      emit(state.copyWith(
        notifications: event.notifications,
        isLoading: false,
      ));
    });

    on<MarkNotificationAsRead>((event, emit) async {
      final updatedLocalReadIds = Set<String>.from(state.localReadIds)..add(event.docId);
      emit(state.copyWith(localReadIds: updatedLocalReadIds));
      try {
        await AdminService.instance.markNotificationRead(event.docId);
      } catch (_) {}
    });

    on<MarkAllNotificationsAsRead>((event, emit) async {
      final updatedLocalReadIds = Set<String>.from(state.localReadIds)..addAll(event.docIds);
      emit(state.copyWith(localReadIds: updatedLocalReadIds));
      try {
        await AdminService.instance.markAllNotificationsRead(event.docIds);
      } catch (_) {}
    });
  }

  @override
  Future<void> close() {
    _notificationsSubscription?.cancel();
    return super.close();
  }
}
