import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../../core/services/firebase_auth_service.dart';
import '../../../../../core/services/donor_service.dart';
import '../../../../admin/data/services/admin_service.dart';
import '../../../../notifications/data/services/notification_service.dart';
import 'login_event.dart';
import 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final FirebaseAuthService _authService = FirebaseAuthService();
  final DonorService _donorService = DonorService();

  LoginBloc() : super(LoginState()) {
    on<TogglePasswordVisibility>((event, emit) {
      emit(state.copyWith(obscurePassword: !state.obscurePassword));
    });

    on<SubmitLogin>((event, emit) async {
      emit(state.copyWith(isLoading: true, errorMessage: () => null));
      try {
        final bool isAdminVerified =
            await AdminService.instance.verifyAdminCredentials(
          event.email,
          event.password,
        );
        if (isAdminVerified) {
          try {
            await _authService.signIn(event.email, event.password);
          } catch (_) {}

          emit(state.copyWith(
            isLoading: false,
            isSuccess: true,
            isAdmin: true,
          ));
          return;
        }

        final user = await _authService.signIn(event.email, event.password);

        if (user != null) {
          final emailToCheck = user.email ?? event.email;
          final bool isAdminUser =
              await AdminService.instance.isAdmin(emailToCheck);

          if (isAdminUser) {
            emit(state.copyWith(
              isLoading: false,
              isSuccess: true,
              isAdmin: true,
            ));
            return;
          }

          final donor = await _donorService.getDonorProfile(user.uid);

          try {
            await NotificationService().checkAndPromptNotification();
          } catch (e) {
            // Log/Prompt notification silently
          }

          emit(state.copyWith(
            isLoading: false,
            isSuccess: true,
            isAdmin: false,
            donor: () => donor,
          ));
        } else {
          emit(state.copyWith(
            isLoading: false,
            errorMessage: () => "Invalid credentials or sign in failed.",
          ));
        }
      } catch (e) {
        emit(state.copyWith(
          isLoading: false,
          errorMessage: () => e.toString(),
        ));
      }
    });

    on<SendPasswordReset>((event, emit) async {
      emit(state.copyWith(
        isPasswordResetSending: true,
        isPasswordResetSuccess: false,
        errorMessage: () => null,
        passwordResetMessage: () => null,
      ));
      try {
        await FirebaseAuth.instance.sendPasswordResetEmail(email: event.email);
        emit(state.copyWith(
          isPasswordResetSending: false,
          isPasswordResetSuccess: true,
          passwordResetMessage: () => "Password reset email sent successfully!",
        ));
      } catch (e) {
        emit(state.copyWith(
          isPasswordResetSending: false,
          isPasswordResetSuccess: false,
          errorMessage: () => e.toString(),
        ));
      }
    });

    on<ClearLoginError>((event, emit) {
      emit(state.copyWith(errorMessage: () => null));
    });

    on<ClearLoginSuccess>((event, emit) {
      emit(state.copyWith(
        isSuccess: false,
        isPasswordResetSuccess: false,
        passwordResetMessage: () => null,
      ));
    });
  }
}
