import '../../../donor_registration/data/models/donor_model.dart';

enum SplashNavigationTarget {
  none,
  adminDashboard,
  mainDashboardWithDonor,
  mainDashboardWithoutDonor,
  login,
  emailVerification,
}

class SplashState {
  final double progress;
  final SplashNavigationTarget target;
  final DonorModel? donor;

  SplashState({
    this.progress = 0.0,
    this.target = SplashNavigationTarget.none,
    this.donor,
  });

  SplashState copyWith({
    double? progress,
    SplashNavigationTarget? target,
    DonorModel? Function()? donor,
  }) {
    return SplashState(
      progress: progress ?? this.progress,
      target: target ?? this.target,
      donor: donor != null ? donor() : this.donor,
    );
  }
}
