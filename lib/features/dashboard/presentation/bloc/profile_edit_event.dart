import '../../../donor_registration/data/models/donor_model.dart';

abstract class ProfileEditEvent {}

class InitProfileEdit extends ProfileEditEvent {
  final DonorModel donor;
  InitProfileEdit(this.donor);
}

class ChangeBloodGroup extends ProfileEditEvent {
  final String bloodGroup;
  ChangeBloodGroup(this.bloodGroup);
}

class ChangeState extends ProfileEditEvent {
  final String? state;
  ChangeState(this.state);
}

class ChangeDistrict extends ProfileEditEvent {
  final String? district;
  ChangeDistrict(this.district);
}

class ChangeConstituency extends ProfileEditEvent {
  final String? constituency;
  ChangeConstituency(this.constituency);
}

class ChangePanchayat extends ProfileEditEvent {
  final String? panchayat;
  ChangePanchayat(this.panchayat);
}

class ChangeDonationStatus extends ProfileEditEvent {
  final bool hasDonated;
  ChangeDonationStatus(this.hasDonated);
}

class ChangeLastDonationDate extends ProfileEditEvent {
  final DateTime? date;
  ChangeLastDonationDate(this.date);
}

class ChangeAvailability extends ProfileEditEvent {
  final bool isAvailable;
  ChangeAvailability(this.isAvailable);
}

class SubmitProfileEdit extends ProfileEditEvent {
  final String name;
  final String age;
  final String phone;
  final String email;
  final DonorModel originalDonor;

  SubmitProfileEdit({
    required this.name,
    required this.age,
    required this.phone,
    required this.email,
    required this.originalDonor,
  });
}

class ClearProfileEditError extends ProfileEditEvent {}
