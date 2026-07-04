abstract class EmergencyRequestEvent {}

class ChangeState extends EmergencyRequestEvent {
  final String? state;
  ChangeState(this.state);
}

class ChangeDistrict extends EmergencyRequestEvent {
  final String? district;
  ChangeDistrict(this.district);
}

class ChangeConstituency extends EmergencyRequestEvent {
  final String? constituency;
  ChangeConstituency(this.constituency);
}

class ChangePanchayat extends EmergencyRequestEvent {
  final String? panchayat;
  ChangePanchayat(this.panchayat);
}

class ChangeBloodGroup extends EmergencyRequestEvent {
  final String? bloodGroup;
  ChangeBloodGroup(this.bloodGroup);
}

class ChangeUnits extends EmergencyRequestEvent {
  final int? units;
  ChangeUnits(this.units);
}

class SubmitEmergencyRequest extends EmergencyRequestEvent {}

class ClearEmergencyRequestError extends EmergencyRequestEvent {}
