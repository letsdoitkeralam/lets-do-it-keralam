import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/admin/presentation/complaints/screens/admin_complaints_screen.dart';
import 'package:blood_group/features/admin/presentation/notifications/screens/send_notification_screen.dart';
import 'package:blood_group/features/admin/presentation/locations/screens/add_location_screen.dart';
import 'package:blood_group/features/auth/presentation/login/screens/login_screen.dart';
import 'package:blood_group/features/admin/presentation/users/screens/admin_user_list_screen.dart';
import 'package:blood_group/features/admin/presentation/emergency_requests/screens/admin_emergency_requests_screen.dart';
import '../bloc/admin_dashboard_bloc.dart';
import '../bloc/admin_dashboard_event.dart';
import '../bloc/admin_dashboard_state.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isScrolled = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  void _onScroll() {
    final bool scrolled = _scrollController.offset > 80;
    if (scrolled != _isScrolled) {
      setState(() {
        _isScrolled = scrolled;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _handleLogout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.creamCard,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          "Logout",
          style: AppTextStyles.cardTitleUnselected.copyWith(
            color: AppColors.darkCrimson,
          ),
        ),
        content: Text(
          "Are you sure you want to log out of the admin panel?",
          style: AppTextStyles.cardBodyUnselected.copyWith(
            color: AppColors.textDark,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              "Cancel",
              style: AppTextStyles.cardBodyUnselected.copyWith(
                color: AppColors.textMedium,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.deepBloodRed,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              "Logout",
              style: AppTextStyles.primaryButtonText.copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (context.mounted) {
        context.read<AdminDashboardBloc>().add(SignOutAdmin());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AdminDashboardBloc()..add(FetchAdminStats()),
      child: BlocConsumer<AdminDashboardBloc, AdminDashboardState>(
        listener: (context, state) {
          if (state.isLoggedOut) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(builder: (context) => const LoginScreen()),
              (route) => false,
            );
          }
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.creamBackground,
            body: AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness:
                    _isScrolled ? Brightness.dark : Brightness.light,
                statusBarBrightness:
                    _isScrolled ? Brightness.light : Brightness.dark,
              ),
              child: SafeArea(
                top: false,
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<AdminDashboardBloc>().add(FetchAdminStats());
                },
                color: AppColors.deepBloodRed,
                backgroundColor: AppColors.creamCard,
                child: SingleChildScrollView(
                  controller: _scrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Premium Top Header
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(
                          left: 24,
                          right: 24,
                          top: 60,
                          bottom: 32,
                        ),
                        decoration: const BoxDecoration(
                          gradient: AppColors.darkBloodGradient,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(32),
                            bottomRight: Radius.circular(32),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Let's do it Admin",
                                      style: AppTextStyles.cardTitleSelected
                                          .copyWith(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                            color: Colors.white.withOpacity(
                                              0.8,
                                            ),
                                          ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      "Hi Admin!",
                                      style: AppTextStyles.cardTitleSelected
                                          .copyWith(
                                            fontSize: 28,
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.15),
                                    shape: BoxShape.circle,
                                  ),
                                  child: IconButton(
                                    icon: const Icon(
                                      Icons.logout_rounded,
                                      color: Colors.white,
                                    ),
                                    onPressed: () => _handleLogout(context),
                                    tooltip: "Logout",
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Statistics Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Overview Stats",
                              style: AppTextStyles.screenTitle.copyWith(
                                fontSize: 18,
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                context.read<AdminDashboardBloc>().add(
                                  FetchAdminStats(),
                                );
                              },
                              icon: const Icon(
                                Icons.sync_rounded,
                                color: AppColors.deepBloodRed,
                              ),
                              tooltip: "Sync Stats",
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Stats Dashboard Grid
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final itemWidth = (constraints.maxWidth - 16) / 2;
                            return Wrap(
                              spacing: 16,
                              runSpacing: 16,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const AdminUserListScreen(),
                                      ),
                                    );
                                  },
                                  child: _buildStatCard(
                                    title: "Total Users",
                                    value: state.stats?['registered_users'],
                                    icon: Icons.people_alt_rounded,
                                    color: Colors.blueAccent,
                                    width: itemWidth,
                                    isLoading: state.isLoadingStats,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const AdminUserListScreen(
                                              onlyDonors: true,
                                            ),
                                      ),
                                    );
                                  },
                                  child: _buildStatCard(
                                    title: "Total Donors",
                                    value: state.stats?['donors'],
                                    icon: Icons.water_drop_rounded,
                                    color: AppColors.deepBloodRed,
                                    width: itemWidth,
                                    isLoading: state.isLoadingStats,
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const AdminComplaintsScreen(),
                                      ),
                                    );
                                  },
                                  child: _buildStatCard(
                                    title: "Complaints",
                                    value: state.stats?['complaints'],
                                    icon: Icons.report_problem_rounded,
                                    color: Colors.amber[700]!,
                                    width: constraints.maxWidth,
                                    isLoading: state.isLoadingStats,
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 32),

                      // Quick Tasks Section
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Text(
                          "Quick Controls",
                          style: AppTextStyles.screenTitle.copyWith(
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Management Option Cards
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          children: [
                            _buildControlCard(
                              title: "Emergency Requests",
                              subtitle:
                                  "Monitor and resolve emergency blood alerts",
                              icon: Icons.campaign_rounded,
                              color: AppColors.deepBloodRed,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AdminEmergencyRequestsScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildControlCard(
                              title: "Complaints Management",
                              subtitle: "View and resolve reported user issues",
                              icon: Icons.security_rounded,
                              color: AppColors.deepBloodRed,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AdminComplaintsScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildControlCard(
                              title: "Send Notification",
                              subtitle:
                                  "Broadcast push alerts to all verified users",
                              icon: Icons.campaign_rounded,
                              color: Colors.orange,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const SendNotificationScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 16),
                            _buildControlCard(
                              title: "Location Management",
                              subtitle:
                                  "Add new states, districts, or panchayats",
                              icon: Icons.add_location_alt_rounded,
                              color: Colors.green,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const AddLocationScreen(),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        },
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int? value,
    required IconData icon,
    required Color color,
    required double width,
    required bool isLoading,
  }) {
    return Container(
      width: width,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.creamCard,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.creamAccent, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.creamDark.withOpacity(0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
            ],
          ),
          const SizedBox(height: 16),
          isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(AppColors.deepBloodRed),
                  ),
                )
              : Text(
                  value != null ? value.toString() : "0",
                  style: AppTextStyles.screenTitle.copyWith(
                    fontSize: 26,
                    fontWeight: FontWeight.w900,
                  ),
                ),
          const SizedBox(height: 4),
          Text(
            title,
            style: AppTextStyles.cardBodyUnselected.copyWith(
              color: AppColors.textMedium,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.creamCard,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.creamAccent, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: AppColors.creamDark.withOpacity(0.2),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppTextStyles.cardTitleUnselected.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: AppTextStyles.cardBodyUnselected.copyWith(
                      fontSize: 12,
                      color: AppColors.textMedium,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.arrow_forward_ios_rounded,
              color: AppColors.textLight,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }
}
