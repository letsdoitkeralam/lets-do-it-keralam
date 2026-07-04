/// Minimal user record saved to Firestore at registration time.
///
/// Fields:
/// - [uid], [name], [phone], [email] — collected at sign-up
/// - [isDonor] — `false` at sign-up; updated to `true` when the user
///   completes the Donor Registration form
/// - [registeredDonorId] — empty at sign-up; set to the donor's display ID
///   (e.g. `DOIT-A3F9C201`) when [isDonor] becomes `true`
class RegisteredUserModel {
  final String uid;
  final String name;
  final String phone;
  final String email;
  final bool isDonor;
  final String registeredDonorId;
  final String fcmToken;
  final String? warningMessage;
  final String? status;
  final String? removalReason;

  const RegisteredUserModel({
    required this.uid,
    required this.name,
    required this.phone,
    required this.email,
    this.isDonor = false,
    this.registeredDonorId = '',
    this.fcmToken = '',
    this.warningMessage,
    this.status,
    this.removalReason,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'phone': phone,
      'email': email,
      'isDonor': isDonor,
      'registeredDonorId': registeredDonorId,
      'fcmToken': fcmToken,
      'warningMessage': warningMessage,
      'status': status,
      'removalReason': removalReason,
    };
  }

  factory RegisteredUserModel.fromMap(Map<String, dynamic> map) {
    return RegisteredUserModel(
      uid: map['uid'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      isDonor: map['isDonor'] ?? false,
      registeredDonorId: map['registeredDonorId'] ?? '',
      fcmToken: map['fcmToken'] ?? '',
      warningMessage: map['warningMessage'],
      status: map['status'],
      removalReason: map['removalReason'],
    );
  }
}
