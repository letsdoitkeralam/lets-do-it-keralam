abstract class DonorSearchCardEvent {}

class SelectState extends DonorSearchCardEvent {
  final String? state;
  SelectState(this.state);
}

class SelectDistrict extends DonorSearchCardEvent {
  final String? district;
  SelectDistrict(this.district);
}

class SelectConstituency extends DonorSearchCardEvent {
  final String? constituency;
  SelectConstituency(this.constituency);
}

class SelectPanchayat extends DonorSearchCardEvent {
  final String? panchayat;
  SelectPanchayat(this.panchayat);
}

class ToggleBloodGroup extends DonorSearchCardEvent {
  final String group;
  ToggleBloodGroup(this.group);
}

class ClearFilters extends DonorSearchCardEvent {}
