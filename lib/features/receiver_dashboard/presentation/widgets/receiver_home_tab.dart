import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:blood_group/features/emergency_request/presentation/screens/emergency_request_screen.dart';
import 'package:blood_group/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:blood_group/features/donor_search/presentation/screens/donor_search_screen.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../dashboard/presentation/widgets/lifeflow_logo.dart';
import '../bloc/receiver_home_bloc.dart';
import '../bloc/receiver_home_event.dart';
import '../bloc/receiver_home_state.dart';
import 'donor_list_item.dart';
import 'receiver_shimmer.dart';

class ReceiverHomeTab extends StatefulWidget {
  const ReceiverHomeTab({super.key});

  @override
  State<ReceiverHomeTab> createState() => _ReceiverHomeTabState();
}

class _ReceiverHomeTabState extends State<ReceiverHomeTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.9, end: 1.15).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReceiverHomeBloc()..add(LoadReceiverHomeData()),
      child: BlocConsumer<ReceiverHomeBloc, ReceiverHomeState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.read<ReceiverHomeBloc>().add(ClearErrorMessage());
          }
        },
        builder: (context, state) {
          final activeRequest = state.activeRequest;
          final isLoadingDonors = state.isLoadingDonors;
          final donorLoadError = state.donorLoadError;
          final filteredDonors = state.filteredDonors;
          final allDonors = state.allDonors;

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
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const NotificationsScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
            body: SafeArea(
              child: isLoadingDonors
                  ? const ReceiverShimmer()
                  : RefreshIndicator(
                      color: AppColors.deepBloodRed,
                      onRefresh: () async {
                        context
                            .read<ReceiverHomeBloc>()
                            .add(LoadReceiverHomeData());
                        await Future.delayed(
                            const Duration(milliseconds: 800));
                      },
                      child: SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(
                          parent: BouncingScrollPhysics(),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 24.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 16),

                            // Greeting Section
                            Text(
                              "Request Support 👋",
                              style: AppTextStyles.screenTitle
                                  .copyWith(fontSize: 24),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Locate verified life-saving donors near you.",
                              style: AppTextStyles.screenSubtitle,
                            ),
                            const SizedBox(height: 24),

                            // Search Bar leading to DonorSearchScreen
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        const DonorSearchScreen(),
                                  ),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 18,
                                  vertical: 16,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.bloodGradient,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.deepBloodRed
                                          .withOpacity(0.35),
                                      blurRadius: 16,
                                      offset: const Offset(0, 6),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                      ),
                                      child: const Icon(
                                        Icons.search_rounded,
                                        color: Colors.white,
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "SEARCH FOR DONORS",
                                            style: AppTextStyles
                                                .cardTitleSelected
                                                .copyWith(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.white,
                                              letterSpacing: 0.8,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            "Find by location, constituency, or blood group",
                                            style: AppTextStyles
                                                .cardBodyUnselected
                                                .copyWith(
                                              color: Colors.white
                                                  .withOpacity(0.9),
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Emergency Request Section
                            activeRequest == null
                                ? GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              const EmergencyRequestScreen(),
                                        ),
                                      );
                                    },
                                    child: Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.creamCard,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(
                                          color: AppColors.creamAccent,
                                          width: 1.5,
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.campaign_outlined,
                                            color: AppColors.textMedium,
                                            size: 24,
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  "Need Blood Urgently?",
                                                  style: AppTextStyles
                                                      .cardTitleUnselected
                                                      .copyWith(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                    color: AppColors.textDark,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  "Create an emergency broadcast to nearby donors",
                                                  style: AppTextStyles
                                                      .cardBodyUnselected
                                                      .copyWith(
                                                    fontSize: 11,
                                                    color: AppColors.textMedium,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            color: AppColors.textLight,
                                            size: 14,
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : Container(
                                    padding: const EdgeInsets.all(20),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFF0F1),
                                      borderRadius: BorderRadius.circular(24),
                                      border: Border.all(
                                        color: AppColors.bloodRed
                                            .withOpacity(0.5),
                                        width: 1.5,
                                      ),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.bloodRed
                                              .withOpacity(0.1),
                                          blurRadius: 15,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            AnimatedBuilder(
                                              animation: _pulseAnimation,
                                              builder: (context, child) {
                                                return Transform.scale(
                                                  scale: _pulseAnimation.value,
                                                  child: Container(
                                                    width: 12,
                                                    height: 12,
                                                    decoration:
                                                        const BoxDecoration(
                                                      color: AppColors
                                                          .deepBloodRed,
                                                      shape: BoxShape.circle,
                                                    ),
                                                  ),
                                                );
                                              },
                                            ),
                                            const SizedBox(width: 8),
                                            Text(
                                              "ACTIVE EMERGENCY BROADCAST",
                                              style: AppTextStyles
                                                  .cardTitleUnselected
                                                  .copyWith(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.deepBloodRed,
                                                letterSpacing: 1.1,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 14),
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    "Required: ${activeRequest['bloodGroup']} Blood",
                                                    style: AppTextStyles
                                                        .cardTitleUnselected
                                                        .copyWith(
                                                      fontSize: 18,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: AppColors.textDark,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Row(
                                                    children: [
                                                      const Icon(
                                                        Icons
                                                            .location_on_rounded,
                                                        size: 14,
                                                        color: AppColors
                                                            .textMedium,
                                                      ),
                                                      const SizedBox(width: 4),
                                                      Expanded(
                                                        child: Text(
                                                          "${activeRequest['panchayat'] != null && (activeRequest['panchayat'] as String).isNotEmpty ? "${activeRequest['panchayat']}, " : ""}${activeRequest['place']}, ${activeRequest['district']}",
                                                          style: AppTextStyles
                                                              .cardBodyUnselected
                                                              .copyWith(
                                                            fontSize: 13,
                                                            color: AppColors
                                                                .textMedium,
                                                          ),
                                                          overflow: TextOverflow
                                                              .ellipsis,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Text(
                                                    "Quantity: ${activeRequest['units']} Unit${activeRequest['units'] > 1 ? 's' : ''} • Alert Sent to Near Donors",
                                                    style: AppTextStyles
                                                        .cardBodyUnselected
                                                        .copyWith(
                                                      fontSize: 11,
                                                      color:
                                                          AppColors.textLight,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                            Container(
                                              width: 50,
                                              height: 50,
                                              decoration: const BoxDecoration(
                                                color: AppColors.deepBloodRed,
                                                shape: BoxShape.circle,
                                              ),
                                              alignment: Alignment.center,
                                              child: Text(
                                                activeRequest['bloodGroup']
                                                    as String,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 18,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 16),
                                        SizedBox(
                                          width: double.infinity,
                                          height: 46,
                                          child: OutlinedButton(
                                            style: OutlinedButton.styleFrom(
                                              side: const BorderSide(
                                                color: AppColors.deepBloodRed,
                                                width: 1.5,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                  12,
                                                ),
                                              ),
                                              foregroundColor:
                                                  AppColors.deepBloodRed,
                                            ),
                                            onPressed:
                                                state.isResolvingRequest
                                                    ? null
                                                    : () {
                                                        context
                                                            .read<
                                                                ReceiverHomeBloc>()
                                                            .add(
                                                              ResolveActiveRequest(
                                                                activeRequest[
                                                                        'id']
                                                                    as String,
                                                              ),
                                                            );
                                                      },
                                            child: state.isResolvingRequest
                                                ? const SizedBox(
                                                    width: 20,
                                                    height: 20,
                                                    child:
                                                        CircularProgressIndicator(
                                                      strokeWidth: 2,
                                                      valueColor:
                                                          AlwaysStoppedAnimation(
                                                        AppColors.deepBloodRed,
                                                      ),
                                                    ),
                                                  )
                                                : const Text(
                                                    "RESOLVE / CANCEL BROADCAST",
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      letterSpacing: 0.8,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                            const SizedBox(height: 24),

                            // Donors List Header
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Verified Active Donors",
                                  style: AppTextStyles.cardTitleUnselected
                                      .copyWith(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: AppColors.textDark,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),

                            // Donors List
                            donorLoadError != null
                                ? Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(32),
                                    decoration: BoxDecoration(
                                      color: AppColors.creamCard,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Column(
                                      children: [
                                        const Icon(
                                          Icons.cloud_off_rounded,
                                          size: 48,
                                          color: AppColors.deepBloodRed,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          "Failed to load donors",
                                          style: AppTextStyles
                                              .cardTitleUnselected
                                              .copyWith(
                                            fontSize: 14,
                                            color: AppColors.textMedium,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          donorLoadError,
                                          style: AppTextStyles
                                              .cardBodyUnselected
                                              .copyWith(
                                            fontSize: 12,
                                            color: AppColors.textLight,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  )
                                : filteredDonors.isEmpty
                                    ? Container(
                                        width: double.infinity,
                                        padding: const EdgeInsets.all(32),
                                        decoration: BoxDecoration(
                                          color: AppColors.creamCard,
                                          borderRadius:
                                              BorderRadius.circular(20),
                                          border: Border.all(
                                            color: AppColors.creamAccent,
                                            width: 1.0,
                                          ),
                                        ),
                                        child: Column(
                                          children: [
                                            const Icon(
                                              Icons.search_off_rounded,
                                              size: 48,
                                              color: AppColors.textLight,
                                            ),
                                            const SizedBox(height: 12),
                                            Text(
                                              allDonors.isEmpty
                                                  ? "No donors registered yet"
                                                  : "No matching donors found",
                                              style: AppTextStyles
                                                  .cardTitleUnselected
                                                  .copyWith(
                                                fontSize: 14,
                                                color: AppColors.textMedium,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              allDonors.isEmpty
                                                  ? "Donors will appear here once they register."
                                                  : "Try modifying your location dropdown filters or blood group chip.",
                                              style: AppTextStyles
                                                  .cardBodyUnselected
                                                  .copyWith(
                                                fontSize: 12,
                                                color: AppColors.textLight,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      )
                                    : Column(
                                        children: [
                                          ListView.separated(
                                            shrinkWrap: true,
                                            physics:
                                                const NeverScrollableScrollPhysics(),
                                            itemCount: filteredDonors.take(state.visibleCount).length,
                                            separatorBuilder: (context, index) =>
                                                const SizedBox(height: 12),
                                            itemBuilder: (context, index) {
                                              return DonorListItem(
                                                donor: filteredDonors[index],
                                              );
                                            },
                                          ),
                                          if (filteredDonors.length > state.visibleCount) ...[
                                            const SizedBox(height: 16),
                                            Center(
                                              child: TextButton.icon(
                                                onPressed: () {
                                                  context.read<ReceiverHomeBloc>().add(LoadMoreDonors());
                                                },
                                                icon: const Icon(
                                                  Icons.expand_more_rounded,
                                                  color: AppColors.deepBloodRed,
                                                ),
                                                label: Text(
                                                  "See More",
                                                  style: AppTextStyles.cardBodyUnselected.copyWith(
                                                    color: AppColors.deepBloodRed,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
