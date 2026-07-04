import '../../../donor_registration/data/models/donor_model.dart';

class DashboardState {
  final int currentIndex;
  final DonorModel? currentDonor;
  final bool isLoading;
  final String? errorMessage;

  DashboardState({
    this.currentIndex = 0,
    this.currentDonor,
    this.isLoading = true,
    this.errorMessage,
  });

  DashboardState copyWith({
    int? currentIndex,
    DonorModel? Function()? currentDonor,
    bool? isLoading,
    String? Function()? errorMessage,
  }) {
    return DashboardState(
      currentIndex: currentIndex ?? this.currentIndex,
      currentDonor: currentDonor != null ? currentDonor() : this.currentDonor,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
