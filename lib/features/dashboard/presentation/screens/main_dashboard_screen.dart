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
import '../../../warning/presentation/bloc/warning_bloc.dart';
import '../../../warning/presentation/bloc/warning_event.dart';
import '../../../warning/presentation/bloc/warning_state.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../auth/presentation/login/screens/login_screen.dart';

class MainDashboardScreen extends StatefulWidget {
  final DonorModel? donor;

  const MainDashboardScreen({super.key, this.donor});

  @override
  State<MainDashboardScreen> createState() => _MainDashboardScreenState();
}

class _MainDashboardScreenState extends State<MainDashboardScreen> {
  bool _dialogShowing = false;
  bool _removalDialogShowing = false;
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
    return MultiBlocProvider(
      providers: [
        BlocProvider<DashboardBloc>(
          create: (context) =>
              DashboardBloc()..add(LoadDashboard(initialDonor: widget.donor)),
        ),
        BlocProvider<WarningBloc>(
          create: (context) => WarningBloc(),
        ),
      ],
      child: MultiBlocListener(
        listeners: [
          BlocListener<DashboardBloc, DashboardState>(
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
          ),
          BlocListener<WarningBloc, WarningState>(
            listener: (context, state) {
              if (state.isShowingRemovalDialog && state.removalMessage != null && !_removalDialogShowing) {
                _removalDialogShowing = true;
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogCtx) {
                    return AlertDialog(
                      backgroundColor: AppColors.creamCard,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Row(
                        children: [
                          const Icon(Icons.report_gmailerrorred_rounded, color: AppColors.deepBloodRed, size: 28),
                          const SizedBox(width: 8),
                          Text(
                            "Account Removed",
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              color: AppColors.darkCrimson,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      content: Text(
                        state.removalMessage!,
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          color: AppColors.textDark,
                          fontSize: 15,
                        ),
                      ),
                      actions: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepBloodRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () async {
                            _removalDialogShowing = false;
                            Navigator.pop(dialogCtx);
                            await FirebaseAuth.instance.signOut();
                            if (context.mounted) {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                                (route) => false,
                              );
                            }
                          },
                          child: const Text("CLOSE"),
                        ),
                      ],
                    );
                  },
                );
              }

              if (state.isShowingDialog && state.warningMessage != null && !_dialogShowing) {
                _dialogShowing = true;
                showDialog(
                  context: context,
                  barrierDismissible: false,
                  builder: (dialogCtx) {
                    return AlertDialog(
                      backgroundColor: AppColors.creamCard,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                      title: Row(
                        children: [
                          const Icon(Icons.warning_amber_rounded, color: AppColors.deepBloodRed, size: 28),
                          const SizedBox(width: 8),
                          Text(
                            "Important Warning",
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              color: AppColors.darkCrimson,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      content: Text(
                        state.warningMessage!,
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          color: AppColors.textDark,
                          fontSize: 15,
                        ),
                      ),
                      actions: [
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepBloodRed,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          onPressed: () {
                            _dialogShowing = false;
                            Navigator.pop(dialogCtx);
                            context.read<WarningBloc>().add(DismissWarning());
                          },
                          child: const Text("CLOSE"),
                        ),
                      ],
                    );
                  },
                );
              }
            },
          ),
        ],
        child: BlocBuilder<DashboardBloc, DashboardState>(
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
    ),
  );
}
}
