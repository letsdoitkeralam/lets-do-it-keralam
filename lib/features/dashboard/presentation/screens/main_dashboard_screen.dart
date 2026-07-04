// ignore_for_file: deprecated_member_use

import 'package:blood_group/features/home/presentation/widgets/home_shimmer.dart';
import 'package:blood_group/features/notifications/data/services/notification_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import '../widgets/home_tab_view.dart';
import '../widgets/tips_tab_view.dart';
import '../widgets/about_tab_view.dart';
import '../widgets/lifeflow_logo.dart';
import '../../../receiver_dashboard/presentation/widgets/receiver_home_tab.dart';
import '../bloc/dashboard_bloc.dart';
import '../bloc/dashboard_event.dart';
import '../bloc/dashboard_state.dart';

class MainDashboardScreen extends StatefulWidget {
  final DonorModel? donor;

  const MainDashboardScreen({super.key, this.donor});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  @override
  void initState() {
    super.initState();
    // Check and prompt for notifications if needed
    WidgetsBinding.instance.addPostFrameCallback((_) {
      NotificationService().checkAndPromptNotification();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          DashboardBloc()..add(LoadDashboard(initialDonor: widget.donor)),
      child: BlocConsumer<DashboardBloc, DashboardState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<DashboardBloc>().add(ClearDashboardError());
          }
        },
        builder: (context, state) {
          final bool isHomeLoading = state.currentDonor == null || state.isLoading;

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
            isHomeLoading
                ? Scaffold(
                    backgroundColor: AppColors.creamBackground,
                    appBar: loadingAppBar,
                    body: const HomeShimmer(),
                  )
                : HomeTabView(
                    donor: state.currentDonor!,
                    onAvailabilityChanged: (val) {
                      context
                          .read<DashboardBloc>()
                          .add(ToggleAvailability(val));
                    },
                    onProfileUpdated: (updated) {
                      context.read<DashboardBloc>().add(UpdateProfile(updated));
                    },
                    onRefresh: () async {
                      context
                          .read<DashboardBloc>()
                          .add(RefreshDashboardProfile());
                    },
                  ),
            const ReceiverHomeTab(),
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
              body: IndexedStack(index: state.currentIndex, children: pages),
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
                  currentIndex: state.currentIndex,
                  onTap: (index) {
                    context.read<DashboardBloc>().add(UpdateTab(index));
                  },
                  backgroundColor: AppColors.creamCard,
                  selectedItemColor: AppColors.deepBloodRed,
                  unselectedItemColor: AppColors.textLight,
                  type: BottomNavigationBarType.fixed,
                  selectedLabelStyle:
                      AppTextStyles.cardTitleUnselected.copyWith(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                  unselectedLabelStyle:
                      AppTextStyles.cardBodyUnselected.copyWith(
                    fontSize: 12,
                  ),
                  elevation: 0,
                  items: const [
                    BottomNavigationBarItem(
                      icon: Icon(Icons.bloodtype_outlined),
                      activeIcon: Icon(Icons.bloodtype),
                      label: 'Donor',
                    ),
                    BottomNavigationBarItem(
                      icon: Icon(Icons.volunteer_activism_outlined),
                      activeIcon: Icon(Icons.volunteer_activism_rounded),
                      label: 'Receiver',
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
        },
      ),
    );
  }
}
