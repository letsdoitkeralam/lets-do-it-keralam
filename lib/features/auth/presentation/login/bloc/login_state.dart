import '../../../../donor_registration/data/models/donor_model.dart';

class LoginState {
  final bool obscurePassword;
  final bool isLoading;
  final bool isPasswordResetSending;
  final bool isPasswordResetSuccess;
  final bool isSuccess;
  final bool isAdmin;
  final DonorModel? donor;
  final String? errorMessage;
  final String? passwordResetMessage;

  LoginState({
    this.obscurePassword = true,
    this.isLoading = false,
    this.isPasswordResetSending = false,
    this.isPasswordResetSuccess = false,
    this.isSuccess = false,
    this.isAdmin = false,
    this.donor,
    this.errorMessage,
    this.passwordResetMessage,
  });

  LoginState copyWith({
    bool? obscurePassword,
    bool? isLoading,
    bool? isPasswordResetSending,
    bool? isPasswordResetSuccess,
    bool? isSuccess,
    bool? isAdmin,
    DonorModel? Function()? donor,
    String? Function()? errorMessage,
    String? Function()? passwordResetMessage,
  }) {
    return LoginState(
      obscurePassword: obscurePassword ?? this.obscurePassword,
      isLoading: isLoading ?? this.isLoading,
      isPasswordResetSending: isPasswordResetSending ?? this.isPasswordResetSending,
      isPasswordResetSuccess: isPasswordResetSuccess ?? this.isPasswordResetSuccess,
      isSuccess: isSuccess ?? this.isSuccess,
      isAdmin: isAdmin ?? this.isAdmin,
      donor: donor != null ? donor() : this.donor,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      passwordResetMessage: passwordResetMessage != null ? passwordResetMessage() : this.passwordResetMessage,
    );
  }
}
