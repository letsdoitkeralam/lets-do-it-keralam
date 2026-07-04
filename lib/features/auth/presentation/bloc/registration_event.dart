abstract class RegistrationEvent {}

class TogglePasswordVisibility extends RegistrationEvent {}

class ToggleConfirmPasswordVisibility extends RegistrationEvent {}

class SubmitRegistration extends RegistrationEvent {
  final String name;
  final String email;
  final String phone;
  final String password;

  SubmitRegistration({
    required this.name,
    required this.email,
    required this.phone,
    required this.password,
  });
}

class ClearRegistrationError extends RegistrationEvent {}
