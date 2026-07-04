import 'dart:async';
import 'package:blood_group/features/admin/data/services/admin_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'admin_complaints_event.dart';
import 'admin_complaints_state.dart';

class AdminComplaintsBloc
    extends Bloc<AdminComplaintsEvent, AdminComplaintsState> {
  final AdminService _adminService = AdminService.instance;
  StreamSubscription? _complaintsSubscription;

  AdminComplaintsBloc() : super(AdminComplaintsState()) {
    on<LoadComplaints>((event, emit) {
      emit(state.copyWith(isLoading: true, errorMessage: () => null));
      _complaintsSubscription?.cancel();
      _complaintsSubscription = _adminService.getComplaintsStream().listen(
        (complaintsList) {
          add(UpdateComplaintsList(complaintsList));
        },
        onError: (error) {
          emit(
            state.copyWith(
              isLoading: false,
              errorMessage: () => error.toString(),
            ),
          );
        },
      );
    });

    on<UpdateComplaintsList>((event, emit) {
      emit(state.copyWith(isLoading: false, complaints: event.complaints));
    });

    on<SendWarningMessage>((event, emit) async {
      emit(
        state.copyWith(
          isSubmitting: true,
          errorMessage: () => null,
          successMessage: () => null,
        ),
      );
      try {
        await _adminService.sendUserWarning(event.userId, event.message, event.complaintId);
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: () => "Warning successfully sent to the user.",
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(isSubmitting: false, errorMessage: () => e.toString()),
        );
      }
    });

    on<ResolveComplaint>((event, emit) async {
      emit(
        state.copyWith(
          isSubmitting: true,
          errorMessage: () => null,
          successMessage: () => null,
        ),
      );
      try {
        await _adminService.resolveComplaint(event.complaintId, event.message);
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: () => "Complaint marked as solved.",
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(isSubmitting: false, errorMessage: () => e.toString()),
        );
      }
    });

    on<RemoveUserAccount>((event, emit) async {
      emit(
        state.copyWith(
          isSubmitting: true,
          errorMessage: () => null,
          successMessage: () => null,
        ),
      );
      try {
        await _adminService.removeUser(event.userId, event.reason);
        emit(
          state.copyWith(
            isSubmitting: false,
            successMessage: () => "User account successfully removed.",
          ),
        );
      } catch (e) {
        emit(
          state.copyWith(isSubmitting: false, errorMessage: () => e.toString()),
        );
      }
    });

    on<ClearComplaintsStatus>((event, emit) {
      emit(
        state.copyWith(errorMessage: () => null, successMessage: () => null),
      );
    });
  }

  @override
  Future<void> close() {
    _complaintsSubscription?.cancel();
    return super.close();
  }
}
