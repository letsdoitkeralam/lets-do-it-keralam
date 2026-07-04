import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/firebase_auth_service.dart';
import '../../../../core/services/donor_service.dart';
import '../../../notifications/data/services/notification_service.dart';
import '../../data/models/registered_user_model.dart';
import 'registration_event.dart';
import 'registration_state.dart';

class RegistrationBloc extends Bloc<RegistrationEvent, RegistrationState> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final DonorService _donorService = DonorService();

  RegistrationBloc() : super(RegistrationState()) {
    on<TogglePasswordVisibility>((event, emit) {
      emit(state.copyWith(obscurePassword: !state.obscurePassword));
    });

    on<ToggleConfirmPasswordVisibility>((event, emit) {
      emit(state.copyWith(obscureConfirmPassword: !state.obscureConfirmPassword));
    });

    on<SubmitRegistration>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: () => null));
      try {
        final user = await _authService.signUp(
          event.email,
          event.password,
        );

        if (user != null) {
          String token = '';
          try {
            final fcmToken = await NotificationService().getAndSaveToken();
            if (fcmToken != null) {
              token = fcmToken;
            }
          } catch (e) {
            // Log FCM failure silently so registration doesn't crash
          }

          await _donorService.saveRegisteredUser(
            RegisteredUserModel(
              uid: user.uid,
              name: event.name,
              phone: event.phone,
              email: event.email,
              fcmToken: token,
            ),
          );

          emit(state.copyWith(isLoading: false, isSuccess: true));
        } else {
          emit(state.copyWith(
            isLoading: false,
            errorMessage: () => "Failed to create user account. Please try again.",
          ));
        }
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: () => e.toString(),
        ));
      }
    });

    on<ClearRegistrationError>((event, emit) {
      emit(state.copyWith(errorMessage: () => null));
    });
  }
}
