import 'package:blood_group/features/admin/data/services/admin_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'send_notification_event.dart';
import 'send_notification_state.dart';

class SendNotificationBloc
    extends Bloc<SendNotificationEvent, SendNotificationState> {
  final AdminService _adminService = AdminService.instance;

  SendNotificationBloc() : super(SendNotificationState()) {
    on<SubmitBroadcastNotification>((event, emit) async {
      emit(
        state.copyWith(
          isSending: true,
          isSuccess: false,
          errorMessage: () => null,
          pendingTitle: () => event.title,
          pendingBody: () => event.body,
        ),
      );
      try {
        await _adminService.sendBroadcastNotification(event.title, event.body);
        emit(state.copyWith(
          isSending: false,
          isSuccess: true,
          pendingTitle: () => null,
          pendingBody: () => null,
        ));
      } catch (e) {
        emit(
          state.copyWith(
            isSending: false,
            errorMessage: () => e.toString(),
            pendingTitle: () => null,
            pendingBody: () => null,
          ),
        );
      }
    });

    on<ClearSendNotificationStatus>((event, emit) {
      emit(state.copyWith(
        isSuccess: false,
        errorMessage: () => null,
        pendingTitle: () => null,
        pendingBody: () => null,
      ));
    });
  }
}
