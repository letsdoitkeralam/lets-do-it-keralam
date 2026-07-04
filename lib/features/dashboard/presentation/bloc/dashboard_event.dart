import '../../../donor_registration/data/models/donor_model.dart';

abstract class DashboardEvent {}

class LoadDashboard extends DashboardEvent {
  final DonorModel? initialDonor;
  LoadDashboard({this.initialDonor});
}

class RefreshDashboardProfile extends DashboardEvent {}

class UpdateTab extends DashboardEvent {
  final int index;
  UpdateTab(this.index);
}

class ToggleAvailability extends DashboardEvent {
  final bool isAvailable;
  ToggleAvailability(this.isAvailable);
}

class UpdateProfile extends DashboardEvent {
  final DonorModel updatedDonor;
  UpdateProfile(this.updatedDonor);
}

class ClearDashboardError extends DashboardEvent {}
