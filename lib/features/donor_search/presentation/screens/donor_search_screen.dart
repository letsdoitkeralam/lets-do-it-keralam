import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../receiver_dashboard/presentation/widgets/donor_list_item.dart';
import '../../../receiver_dashboard/presentation/widgets/donor_search_card.dart';
import '../bloc/donor_search_bloc.dart';
import '../bloc/donor_search_event.dart';
import '../bloc/donor_search_state.dart';

class DonorSearchScreen extends StatelessWidget {
  const DonorSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DonorSearchBloc()..add(LoadDonors()),
      child: BlocBuilder<DonorSearchBloc, DonorSearchState>(
        builder: (context, state) {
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
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.darkCrimson,
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                "Search Donors",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 12.0,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Donor Search Card
                    DonorSearchCard(
                      onLocationChanged:
                          (stateVal, districtVal, constituencyVal, panchayatVal) {
                        context.read<DonorSearchBloc>().add(
                              ChangeLocationFilters(
                                state: stateVal,
                                district: districtVal,
                                constituency: constituencyVal,
                                panchayat: panchayatVal,
                              ),
                            );
                      },
                      onBloodGroupFilterChanged: (val) {
                        context
                            .read<DonorSearchBloc>()
                            .add(ChangeBloodGroupFilter(val));
                      },
                    ),
                    const SizedBox(height: 24),

                    // Donors List Header
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Search Results",
                          style: AppTextStyles.cardTitleUnselected.copyWith(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Donors List
                    state.isLoading
                        ? const Center(
                            child: Padding(
                              padding: EdgeInsets.symmetric(vertical: 32),
                              child: CircularProgressIndicator(
                                color: AppColors.deepBloodRed,
                              ),
                            ),
                          )
                        : state.errorMessage != null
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
                                      style: AppTextStyles.cardTitleUnselected
                                          .copyWith(
                                        fontSize: 14,
                                        color: AppColors.textMedium,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      state.errorMessage!,
                                      style: AppTextStyles.cardBodyUnselected
                                          .copyWith(
                                        fontSize: 12,
                                        color: AppColors.textLight,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              )
                            : state.filteredDonors.isEmpty
                                ? Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(32),
                                    decoration: BoxDecoration(
                                      color: AppColors.creamCard,
                                      borderRadius: BorderRadius.circular(20),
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
                                          state.allDonors.isEmpty
                                              ? "No donors registered yet"
                                              : "No matching donors found",
                                          style:
                                              AppTextStyles.cardTitleUnselected
                                                  .copyWith(
                                            fontSize: 14,
                                            color: AppColors.textMedium,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          state.allDonors.isEmpty
                                              ? "Donors will appear here once they register."
                                              : "Try modifying your location dropdown filters or blood group chip.",
                                          style:
                                              AppTextStyles.cardBodyUnselected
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
                                        itemCount: state.filteredDonors.take(state.visibleCount).length,
                                        separatorBuilder: (context, index) =>
                                            const SizedBox(height: 12),
                                        itemBuilder: (context, index) {
                                          return DonorListItem(
                                            donor: state.filteredDonors[index],
                                          );
                                        },
                                      ),
                                      if (state.filteredDonors.length > state.visibleCount) ...[
                                        const SizedBox(height: 16),
                                        Center(
                                          child: TextButton.icon(
                                            onPressed: () {
                                              context.read<DonorSearchBloc>().add(LoadMoreSearchDonors());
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
          );
        },
      ),
    );
  }
}
