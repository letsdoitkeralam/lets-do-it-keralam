import 'package:flutter/material.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import '../../../../features/home/presentation/screens/home_screen.dart';

/// Thin wrapper kept for backward compatibility with [MainDashboardScreen].
///
/// All UI logic has moved to [HomeScreen] inside the `home` feature folder.
class HomeTabView extends StatelessWidget {
  final DonorModel donor;
  final ValueChanged<bool> onAvailabilityChanged;
  final ValueChanged<DonorModel> onProfileUpdated;
  final Future<void> Function() onRefresh;

  const HomeTabView({
    super.key,
    required this.donor,
    required this.onAvailabilityChanged,
    required this.onProfileUpdated,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return HomeScreen(
      donor: donor,
      onAvailabilityChanged: onAvailabilityChanged,
      onProfileUpdated: onProfileUpdated,
      onRefresh: onRefresh,
    );
  }
}
