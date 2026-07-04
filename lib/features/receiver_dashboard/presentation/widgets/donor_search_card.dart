// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/location_service.dart';
import '../bloc/donor_search_card_bloc.dart';
import '../bloc/donor_search_card_event.dart';
import '../bloc/donor_search_card_state.dart';

class DonorSearchCard extends StatelessWidget {
  final Function(
    String? state,
    String? district,
    String? constituency,
    String? panchayat,
  ) onLocationChanged;
  final ValueChanged<String?> onBloodGroupFilterChanged;

  const DonorSearchCard({
    super.key,
    required this.onLocationChanged,
    required this.onBloodGroupFilterChanged,
  });

  final List<String> _bloodGroups = const [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  InputDecoration _buildDropdownDecoration(String hint, IconData prefixIcon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.cardBodyUnselected.copyWith(
        color: AppColors.textLight,
        fontSize: 13,
      ),
      prefixIcon: Icon(prefixIcon, color: AppColors.textMedium, size: 18),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.creamAccent, width: 1.0),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(
          color: AppColors.creamAccent.withOpacity(0.5),
          width: 1.0,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.deepBloodRed, width: 1.5),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.creamAccent, width: 1.0),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DonorSearchCardBloc(),
      child: BlocConsumer<DonorSearchCardBloc, DonorSearchCardState>(
        listenWhen: (previous, current) =>
            previous.selectedState != current.selectedState ||
            previous.selectedDistrict != current.selectedDistrict ||
            previous.selectedConstituency != current.selectedConstituency ||
            previous.selectedPanchayat != current.selectedPanchayat ||
            previous.selectedBloodGroup != current.selectedBloodGroup,
        listener: (context, state) {
          onLocationChanged(
            state.selectedState,
            state.selectedDistrict,
            state.selectedConstituency,
            state.selectedPanchayat,
          );
          onBloodGroupFilterChanged(state.selectedBloodGroup);
        },
        builder: (context, state) {
          return Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.creamCard,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: AppColors.creamAccent, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Find Matching Donors",
                      style: AppTextStyles.cardTitleUnselected.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkCrimson,
                      ),
                    ),
                    if (state.hasActiveFilters)
                      TextButton.icon(
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          foregroundColor: AppColors.deepBloodRed,
                        ),
                        onPressed: () {
                          context.read<DonorSearchCardBloc>().add(ClearFilters());
                        },
                        icon: const Icon(Icons.refresh_rounded, size: 15),
                        label: const Text(
                          "Clear All",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 14),

                // Dropdowns layout (State & District in Row, Constituency & Panchayat in another Row)
                Row(
                  children: [
                    // State Dropdown
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: state.selectedState,
                        isExpanded: true,
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          color: AppColors.textDark,
                          fontSize: 13,
                        ),
                        decoration: _buildDropdownDecoration(
                          "State",
                          Icons.map_outlined,
                        ),
                        dropdownColor: Colors.white,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: AppColors.textMedium,
                          size: 20,
                        ),
                        items: LocationService.locations.keys.map((stateVal) {
                          return DropdownMenuItem<String>(
                            value: stateVal,
                            child: Text(
                              stateVal,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          context
                              .read<DonorSearchCardBloc>()
                              .add(SelectState(value));
                        },
                      ),
                    ),
                    const SizedBox(width: 10),

                    // District Dropdown
                    Expanded(
                      child: GestureDetector(
                        onTap: state.selectedState == null
                            ? () {
                                ScaffoldMessenger.of(context).clearSnackBars();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Select State for choosing district",
                                      style: AppTextStyles.cardBodySelected
                                          .copyWith(
                                        color: AppColors.creamBackground,
                                      ),
                                    ),
                                    backgroundColor: AppColors.deepBloodRed,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            : null,
                        child: AbsorbPointer(
                          absorbing: state.selectedState == null,
                          child: DropdownButtonFormField<String>(
                            value: state.selectedDistrict,
                            isExpanded: true,
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              color: AppColors.textDark,
                              fontSize: 13,
                            ),
                            decoration: _buildDropdownDecoration(
                              state.selectedState == null
                                  ? "Select State first"
                                  : "Select District",
                              Icons.location_city_outlined,
                            ),
                            dropdownColor: Colors.white,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textMedium,
                              size: 20,
                            ),
                            items: state.selectedState == null
                                ? null
                                : LocationService
                                    .locations[state.selectedState]!.keys
                                    .map((districtVal) {
                                    return DropdownMenuItem<String>(
                                      value: districtVal,
                                      child: Text(
                                        districtVal,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedState == null
                                ? null
                                : (value) {
                                    context
                                        .read<DonorSearchCardBloc>()
                                        .add(SelectDistrict(value));
                                  },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Constituency & Panchayat Dropdowns Row
                Row(
                  children: [
                    // Constituency / City Dropdown
                    Expanded(
                      child: GestureDetector(
                        onTap: state.selectedDistrict == null
                            ? () {
                                ScaffoldMessenger.of(context).clearSnackBars();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Select District for choosing constituency",
                                      style: AppTextStyles.cardBodySelected
                                          .copyWith(
                                        color: AppColors.creamBackground,
                                      ),
                                    ),
                                    backgroundColor: AppColors.deepBloodRed,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            : null,
                        child: AbsorbPointer(
                          absorbing: state.selectedDistrict == null,
                          child: DropdownButtonFormField<String>(
                            value: state.selectedConstituency,
                            isExpanded: true,
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              color: AppColors.textDark,
                              fontSize: 13,
                            ),
                            decoration: _buildDropdownDecoration(
                              "Constituency",
                              Icons.location_on_outlined,
                            ),
                            dropdownColor: Colors.white,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textMedium,
                              size: 20,
                            ),
                            items: state.selectedDistrict == null
                                ? null
                                : LocationService
                                    .locations[state.selectedState]![
                                        state.selectedDistrict]!.keys
                                    .map((constituencyVal) {
                                    return DropdownMenuItem<String>(
                                      value: constituencyVal,
                                      child: Text(
                                        constituencyVal,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedDistrict == null
                                ? null
                                : (value) {
                                    context
                                        .read<DonorSearchCardBloc>()
                                        .add(SelectConstituency(value));
                                  },
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),

                    // Panchayat Dropdown
                    Expanded(
                      child: GestureDetector(
                        onTap: state.selectedConstituency == null
                            ? () {
                                ScaffoldMessenger.of(context).clearSnackBars();
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      "Select Constituency for choosing panchayat",
                                      style: AppTextStyles.cardBodySelected
                                          .copyWith(
                                        color: AppColors.creamBackground,
                                      ),
                                    ),
                                    backgroundColor: AppColors.deepBloodRed,
                                    behavior: SnackBarBehavior.floating,
                                  ),
                                );
                              }
                            : null,
                        child: AbsorbPointer(
                          absorbing: state.selectedConstituency == null,
                          child: DropdownButtonFormField<String>(
                            value: state.selectedPanchayat,
                            isExpanded: true,
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              color: AppColors.textDark,
                              fontSize: 13,
                            ),
                            decoration: _buildDropdownDecoration(
                              "Panchayat",
                              Icons.pin_drop_outlined,
                            ),
                            dropdownColor: Colors.white,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textMedium,
                              size: 20,
                            ),
                            items: state.selectedConstituency == null
                                ? null
                                : LocationService
                                    .locations[state.selectedState]![
                                        state.selectedDistrict]![
                                        state.selectedConstituency]!
                                    .map((panchayatVal) {
                                    return DropdownMenuItem<String>(
                                      value: panchayatVal,
                                      child: Text(
                                        panchayatVal,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedConstituency == null
                                ? null
                                : (value) {
                                    context
                                        .read<DonorSearchCardBloc>()
                                        .add(SelectPanchayat(value));
                                  },
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Blood Group filters title
                Text(
                  "Filter by Blood Group",
                  style: AppTextStyles.cardBodyUnselected.copyWith(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textMedium,
                  ),
                ),
                const SizedBox(height: 8),

                // Filter chips list
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    itemCount: _bloodGroups.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final group = _bloodGroups[index];
                      final bool isSelected = state.selectedBloodGroup == group;

                      return GestureDetector(
                        onTap: () {
                          context
                              .read<DonorSearchCardBloc>()
                              .add(ToggleBloodGroup(group));
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            gradient:
                                isSelected ? AppColors.darkBloodGradient : null,
                            color: isSelected ? null : Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.transparent
                                  : AppColors.creamAccent,
                              width: 1.2,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: AppColors.deepBloodRed
                                          .withOpacity(0.2),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ]
                                : [],
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            group,
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textDark,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
