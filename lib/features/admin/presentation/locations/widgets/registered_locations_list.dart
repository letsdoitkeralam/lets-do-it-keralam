import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shimmer/shimmer.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/admin/presentation/locations/bloc/location_bloc.dart';
import 'package:blood_group/features/admin/presentation/locations/bloc/location_event.dart';
import '../bloc/registered_locations_list_bloc.dart';
import '../bloc/registered_locations_list_event.dart';
import '../bloc/registered_locations_list_state.dart';

class LocationItem {
  final String state;
  final String district;
  final String constituency;
  final String panchayat;

  LocationItem({
    required this.state,
    required this.district,
    required this.constituency,
    required this.panchayat,
  });
}

class RegisteredLocationsList extends StatefulWidget {
  final List<LocationItem> items;
  final bool isLoading;
  final bool isDeleting;
  final Function({
    required String state,
    String? district,
    String? constituency,
    String? panchayat,
  }) onDelete;

  const RegisteredLocationsList({
    super.key,
    required this.items,
    required this.isLoading,
    required this.isDeleting,
    required this.onDelete,
  });

  @override
  State<RegisteredLocationsList> createState() =>
      _RegisteredLocationsListState();
}

class _RegisteredLocationsListState extends State<RegisteredLocationsList> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisteredLocationsListBloc(),
      child: BlocBuilder<RegisteredLocationsListBloc,
          RegisteredLocationsListState>(
        builder: (context, state) {
          final filteredItems = widget.items.where((item) {
            if (state.searchQuery.isEmpty) return true;
            final q = state.searchQuery.trim().toLowerCase();
            return item.state.toLowerCase().contains(q) ||
                item.district.toLowerCase().contains(q) ||
                item.constituency.toLowerCase().contains(q) ||
                item.panchayat.toLowerCase().contains(q);
          }).toList();

          // Sync text controller if query gets reset from elsewhere
          if (state.searchQuery.isEmpty && _searchController.text.isNotEmpty) {
            _searchController.clear();
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Active Locations Title
              Text(
                "Registered Locations",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
              ),
              const SizedBox(height: 16),

              // Search Bar
              TextField(
                controller: _searchController,
                onChanged: (val) {
                  context
                      .read<RegisteredLocationsListBloc>()
                      .add(UpdateListSearchQuery(val));
                  // Synchronize with the parent LocationBloc search query if needed
                  context.read<LocationBloc>().add(UpdateSearchQuery(val));
                },
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  fontSize: 14,
                  color: AppColors.textDark,
                ),
                decoration: InputDecoration(
                  hintText: "Search state, district, or panchayat...",
                  hintStyle: AppTextStyles.cardBodyUnselected.copyWith(
                    color: AppColors.textLight,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.textMedium,
                    size: 20,
                  ),
                  suffixIcon: state.searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: AppColors.textMedium,
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            context
                                .read<RegisteredLocationsListBloc>()
                                .add(UpdateListSearchQuery(""));
                            context
                                .read<LocationBloc>()
                                .add(UpdateSearchQuery(""));
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.creamAccent,
                      width: 1.0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(
                      color: AppColors.deepBloodRed,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // List View or Empty State
              if (widget.isLoading)
                const LocationListShimmer()
              else if (filteredItems.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 32),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Icon(
                        Icons.location_off_rounded,
                        size: 48,
                        color: AppColors.textLight.withValues(alpha: 0.5),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "No matching locations found",
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          color: AppColors.textMedium,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredItems.take(state.visibleCount).length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final item = filteredItems[index];
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.creamCard,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.creamAccent,
                          width: 1.2,
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.softRose,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.pin_drop_rounded,
                              color: AppColors.deepBloodRed,
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.panchayat,
                                  style: AppTextStyles.cardTitleUnselected
                                      .copyWith(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  "${item.constituency}, ${item.district}, ${item.state}",
                                  style:
                                      AppTextStyles.cardBodyUnselected.copyWith(
                                    fontSize: 11,
                                    color: AppColors.textMedium,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              color: widget.isDeleting
                                  ? AppColors.textLight
                                  : AppColors.deepBloodRed,
                              size: 22,
                            ),
                            onPressed: widget.isDeleting
                                ? null
                                : () => widget.onDelete(
                                      state: item.state,
                                      district: item.district,
                                      constituency: item.constituency,
                                      panchayat: item.panchayat,
                                    ),
                            tooltip: "Delete location",
                          ),
                        ],
                      ),
                    );
                  },
                ),
              if (filteredItems.isNotEmpty &&
                  filteredItems.length > state.visibleCount) ...[
                const SizedBox(height: 16),
                Center(
                  child: Builder(
                    builder: (btnContext) => TextButton.icon(
                      onPressed: () {
                        btnContext
                            .read<RegisteredLocationsListBloc>()
                            .add(LoadMoreLocations());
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
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class LocationListShimmer extends StatelessWidget {
  const LocationListShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: AppColors.creamAccent,
      highlightColor: AppColors.creamBackground,
      child: Column(
        children: List.generate(
          3,
          (index) => Padding(
            padding: const EdgeInsets.only(bottom: 12.0),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.creamAccent, width: 1.2),
              ),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 120,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          width: 180,
                          height: 11,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
