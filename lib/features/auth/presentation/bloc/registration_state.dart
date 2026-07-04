class RegistrationState {
  final bool obscurePassword;
  final bool obscureConfirmPassword;
  final bool isLoading;
  final bool isSuccess;
  final String? errorMessage;

  RegistrationState({
    this.obscurePassword = true,
    this.obscureConfirmPassword = true,
    this.isLoading = false,
    this.isSuccess = false,
    this.errorMessage,
  });

  RegistrationState copyWith({
    bool? obscurePassword,
    bool? obscureConfirmPassword,
    bool? isLoading,
    bool? isSuccess,
    String? Function()? errorMessage,
  }) {
    return RegistrationState(
      obscurePassword: obscurePassword ?? this.obscurePassword,
      obscureConfirmPassword: obscureConfirmPassword ?? this.obscureConfirmPassword,
      isLoading: isLoading ?? this.isLoading,
      isSuccess: isSuccess ?? this.isSuccess,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
