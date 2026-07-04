abstract class LoginEvent {}

class TogglePasswordVisibility extends LoginEvent {}

class SubmitLogin extends LoginEvent {
  final String email;
  final String password;
  SubmitLogin({required this.email, required this.password});
}

class SendPasswordReset extends LoginEvent {
  final String email;
  SendPasswordReset({required this.email});
}

class ClearLoginError extends LoginEvent {}
class ClearLoginSuccess extends LoginEvent {}
