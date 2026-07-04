import '../../../donor_registration/data/models/donor_model.dart';

abstract class DonorRegistrationEvent {}

class ChangeBloodGroup extends DonorRegistrationEvent {
  final String bloodGroup;
  ChangeBloodGroup(this.bloodGroup);
}

class ChangeState extends DonorRegistrationEvent {
  final String? state;
  ChangeState(this.state);
}

class ChangeDistrict extends DonorRegistrationEvent {
  final String? district;
  ChangeDistrict(this.district);
}

class ChangeConstituency extends DonorRegistrationEvent {
  final String? constituency;
  ChangeConstituency(this.constituency);
}

class ChangePanchayat extends DonorRegistrationEvent {
  final String? panchayat;
  ChangePanchayat(this.panchayat);
}

class ChangeDonationStatus extends DonorRegistrationEvent {
  final bool hasDonated;
  ChangeDonationStatus(this.hasDonated);
}

class ChangeLastDonationDate extends DonorRegistrationEvent {
  final DateTime? date;
  ChangeLastDonationDate(this.date);
}

class ChangeAvailability extends DonorRegistrationEvent {
  final bool isAvailable;
  ChangeAvailability(this.isAvailable);
}

class SubmitDonorRegistration extends DonorRegistrationEvent {
  final String name;
  final String age;
  final String phone;
  final String email;

  SubmitDonorRegistration({
    required this.name,
    required this.age,
    required this.phone,
    required this.email,
  });
}

class ClearDonorRegistrationError extends DonorRegistrationEvent {}
