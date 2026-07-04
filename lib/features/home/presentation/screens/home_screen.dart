// ignore_for_file: deprecated_member_use

import 'package:blood_group/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:blood_group/features/dashboard/presentation/screens/profile_edit_screen.dart';
import 'package:blood_group/features/dashboard/presentation/widgets/availability_switch_card.dart';
import 'package:blood_group/features/dashboard/presentation/widgets/lifeflow_logo.dart';
import 'package:blood_group/features/dashboard/presentation/widgets/personal_details_section.dart';
import 'package:blood_group/features/donor_registration/data/models/donor_model.dart';
import 'package:blood_group/features/donor_registration/presentation/screens/donor_registration_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../../core/constants/colors.dart';
import '../../../../../core/constants/text_styles.dart';
import '../widgets/donor_id_card.dart';
import '../widgets/incomplete_profile_banner.dart';
import '../widgets/blood_compat_banner.dart';
import '../widgets/logout_button.dart';
import '../widgets/recent_donation_warning_banner.dart';

/// Home tab — two distinct states based on whether the user has completed
/// donor registration (i.e. a document exists in the `donors` collection).
///
/// **Not a donor yet** — shows a "Register as Donor" banner + teaser card.
/// **Registered donor** — shows full donor card, availability switch,
///   personal details section, and blood compatibility banner.
class HomeScreen extends StatelessWidget {
  final DonorModel donor;
  final ValueChanged<bool> onAvailabilityChanged;
  final ValueChanged<DonorModel> onProfileUpdated;
  final Future<void> Function() onRefresh;

  const HomeScreen({
    super.key,
    required this.donor,
    required this.onAvailabilityChanged,
    required this.onProfileUpdated,
    required this.onRefresh,
  });

  /// A donor is considered "registered" when they have a blood group, age,
  /// and location — i.e. they have submitted the Donor Registration form.
  bool get _isDonorRegistered =>
      donor.bloodGroup.trim().isNotEmpty &&
      donor.location.trim().isNotEmpty &&
      donor.age > 0;

  Future<void> _openProfileEdit(BuildContext context) async {
    final updated = await Navigator.of(context).push<DonorModel>(
      MaterialPageRoute(builder: (_) => ProfileEditScreen(donor: donor)),
    );
    if (updated != null) onProfileUpdated(updated);
  }

  void _openDonorRegistration(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const DonorRegistrationScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final registered = _isDonorRegistered;

    if (!registered) {
      return Scaffold(
        backgroundColor: AppColors.creamBackground,
        appBar: AppBar(
          systemOverlayStyle: const SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          backgroundColor: AppColors.creamBackground,
          scrolledUnderElevation: 0,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const LifeFlowLogo(
            iconColor: AppColors.deepBloodRed,
            textColor: AppColors.darkCrimson,
            fontSize: 20,
            iconSize: 22,
          ),
          actions: [
            IconButton(
              icon: const Icon(
                Icons.notifications_outlined,
                color: AppColors.darkCrimson,
              ),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const NotificationsScreen()),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(
              left: 24.0,
              right: 24.0,
              top: 16.0,
              bottom: 24.0,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Greeting ────────────────────────────────────────────────
                Text(
                  'Hello, ${donor.name.isNotEmpty ? donor.name : 'there'} 👋',
                  style: AppTextStyles.screenTitle.copyWith(fontSize: 24),
                ),
                const SizedBox(height: 4),
                Text(
                  'Welcome to Lets do it keralam! Register as a donor to get started.',
                  style: AppTextStyles.screenSubtitle,
                ),
                const SizedBox(height: 24),

                RegisterAsDonorBanner(
                  onRegister: () => _openDonorRegistration(context),
                ),
                const Spacer(),
                const LogoutButton(),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: AppColors.creamBackground,
        scrolledUnderElevation: 0,
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const LifeFlowLogo(
          iconColor: AppColors.deepBloodRed,
          textColor: AppColors.darkCrimson,
          fontSize: 20,
          iconSize: 22,
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
              color: AppColors.darkCrimson,
            ),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
          IconButton(
            icon: const Icon(
              Icons.person_outline_rounded,
              color: AppColors.darkCrimson,
            ),
            onPressed: () => _openProfileEdit(context),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.deepBloodRed,
          backgroundColor: AppColors.creamCard,
          onRefresh: onRefresh,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.only(
                  left: 24.0,
                  right: 24.0,
                  top: 16.0,
                  bottom: 24.0,
                ),
                sliver: SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Greeting ────────────────────────────────────────────────
                      Text(
                        'Hello, ${donor.name.isNotEmpty ? donor.name : 'there'} 👋',
                        style: AppTextStyles.screenTitle.copyWith(fontSize: 24),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'You are ready to save lives in ${donor.location}.',
                        style: AppTextStyles.screenSubtitle,
                      ),
                      const SizedBox(height: 24),

                      DonorIdCard(
                        donor: donor,
                        onTapStatus: () =>
                            onAvailabilityChanged(!donor.isAvailable),
                      ),
                      const SizedBox(height: 28),

                      AvailabilitySwitchCard(
                        isAvailable: donor.isAvailable,
                        onAvailabilityChanged: onAvailabilityChanged,
                      ),
                      if (donor.isAvailable && donor.hasDonatedRecently) ...[
                        const SizedBox(height: 12),
                        RecentDonationWarningBanner(
                          remainingDays: donor.daysUntilNextEligibleDonation,
                        ),
                      ],
                      const SizedBox(height: 24),

                      PersonalDetailsSection(donor: donor),
                      const SizedBox(height: 28),

                      BloodCompatBanner(bloodGroup: donor.bloodGroup),
                      const SizedBox(height: 36),

                      const LogoutButton(),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
