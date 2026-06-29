// ignore_for_file: deprecated_member_use

import 'package:blood_group/features/home/presentation/widgets/home_shimmer.dart';
import 'package:blood_group/features/notifications/data/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/donor_service.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import '../widgets/home_tab_view.dart';
import '../widgets/tips_tab_view.dart';
import '../widgets/about_tab_view.dart';
import '../widgets/lifeflow_logo.dart';
import '../../../receiver_dashboard/presentation/widgets/receiver_home_tab.dart';

class MainDashboardScreen extends StatefulWidget {
  /// Pass an already-loaded [DonorModel] (login / splash flow).
  /// Leave null after registration — the screen will fetch the profile itself.
  final DonorModel? donor;

  const MainDashboardScreen({super.key, this.donor});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  int _currentIndex = 0;
  DonorModel? _currentDonor;
  final DonorService _donorService = DonorService();

  @override
  void initState() {
    super.initState();
    if (widget.donor != null) {
      _currentDonor = widget.donor;
    } else {
      _fetchDonorProfile();
    }
    // Check and prompt for notifications if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().checkAndPromptNotification();
    });
  }

  /// Fetches the donor profile from Firestore when none was passed in.
  ///
  /// Priority:
  /// 1. `donors` collection — full donor profile (registered via Donor Registration form)
  /// 2. `registered_users` collection — basic sign-up info (name, email, phone)
  ///    Used as a fallback so the greeting shows the correct name even before
  ///    the user has completed donor registration.
  Future<void> _fetchDonorProfile() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        // Try donors collection first
        final donor = await _donorService.getDonorProfile(uid);
        if (donor != null) {
          if (mounted) setState(() => _currentDonor = donor);
        } else {
          // Not a donor yet — read basic info from registered_users for the greeting
          final registeredUser = await _donorService.getRegisteredUser(uid);
          if (mounted) {
            setState(() {
              _currentDonor = DonorModel(
                donorId: uid,
                donorDisplayId: DonorModel.generateDisplayId(uid),
                name: registeredUser?.name ?? '',
                bloodGroup: '', // empty → HomeScreen shows Register banner
                age: 0,
                phone: registeredUser?.phone ?? '',
                email:
                    registeredUser?.email ??
                    FirebaseAuth.instance.currentUser?.email ??
                    '',
                location: '',
                lastDonationDate: '',
                isAvailable: false,
                panchayat: '',
                constituency: '',
                district: '',
                state: '',
              );
            });
          }
        }
      }
    } catch (e) {
      debugPrint('\x1B[33m[DASHBOARD] Failed to load profile: $e\x1B[0m');
    }
  }

  Future<void> _toggleAvailability(bool newValue) async {
    if (_currentDonor == null) return;
    final oldAvailability = _currentDonor!.isAvailable;
    setState(() {
      _currentDonor = _currentDonor!.copyWith(isAvailable: newValue);
    });

    try {
      await _donorService.saveDonorProfile(_currentDonor!);
    } catch (e) {
      setState(() {
        _currentDonor = _currentDonor!.copyWith(isAvailable: oldAvailability);
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _updateProfile(DonorModel updatedDonor) async {
    final oldDonor = _currentDonor;
    setState(() {
      _currentDonor = updatedDonor;
    });

    try {
      await _donorService.saveDonorProfile(updatedDonor);
    } catch (e) {
      setState(() {
        _currentDonor = oldDonor;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isHomeLoading = _currentDonor == null;

    final loadingAppBar = AppBar(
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
          onPressed: null,
        ),
      ],
    );

    final List<Widget> pages = [
      const ReceiverHomeTab(),
      isHomeLoading
          ? Scaffold(
              backgroundColor: AppColors.creamBackground,
              appBar: loadingAppBar,
              body: const HomeShimmer(),
            )
          : HomeTabView(
              donor: _currentDonor!,
              onAvailabilityChanged: _toggleAvailability,
              onProfileUpdated: _updateProfile,
              onRefresh: _fetchDonorProfile,
            ),
      const TipsTabView(),
      const AboutTabView(),
    ];

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        body: IndexedStack(index: _currentIndex, children: pages),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            boxShadow: [
              BoxShadow(
                color: AppColors.creamDark.withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, -4),
              ),
            ],
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            backgroundColor: AppColors.creamCard,
            selectedItemColor: AppColors.deepBloodRed,
            unselectedItemColor: AppColors.textLight,
            type: BottomNavigationBarType.fixed,
            selectedLabelStyle: AppTextStyles.cardTitleUnselected.copyWith(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
            unselectedLabelStyle: AppTextStyles.cardBodyUnselected.copyWith(
              fontSize: 12,
            ),
            elevation: 0,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.volunteer_activism_outlined),
                activeIcon: Icon(Icons.volunteer_activism_rounded),
                label: 'Receiver',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bloodtype_outlined),
                activeIcon: Icon(Icons.bloodtype),
                label: 'Donor',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.health_and_safety_outlined),
                activeIcon: Icon(Icons.health_and_safety_rounded),
                label: 'Tips',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.info_outline_rounded),
                activeIcon: Icon(Icons.info_rounded),
                label: 'About',
              ),
            ],
          ),
        ),
      ),
    );
  }
}
