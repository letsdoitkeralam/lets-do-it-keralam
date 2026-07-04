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
        ),
      );
      try {
        await _adminService.sendBroadcastNotification(event.title, event.body);
        emit(state.copyWith(isSending: false, isSuccess: true));
      } catch (e) {
        emit(
          state.copyWith(isSending: false, errorMessage: () => e.toString()),
        );
      }
    });

    on<ClearSendNotificationStatus>((event, emit) {
      emit(state.copyWith(isSuccess: false, errorMessage: () => null));
    });
  }
}
