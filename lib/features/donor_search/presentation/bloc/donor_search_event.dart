import '../../../donor_registration/data/models/donor_model.dart';

abstract class DonorSearchEvent {}

class LoadDonors extends DonorSearchEvent {}

class UpdateDonorsList extends DonorSearchEvent {
  final List<DonorModel> donors;
  UpdateDonorsList(this.donors);
}

class DonorsLoadErrorOccurred extends DonorSearchEvent {
  final String error;
  DonorsLoadErrorOccurred(this.error);
}

class ChangeLocationFilters extends DonorSearchEvent {
  final String? state;
  final String? district;
  final String? constituency;
  final String? panchayat;

  ChangeLocationFilters({
    this.state,
    this.district,
    this.constituency,
    this.panchayat,
  });
}

class ChangeBloodGroupFilter extends DonorSearchEvent {
  final String? bloodGroup;
  ChangeBloodGroupFilter(this.bloodGroup);
}

class LoadMoreSearchDonors extends DonorSearchEvent {}

