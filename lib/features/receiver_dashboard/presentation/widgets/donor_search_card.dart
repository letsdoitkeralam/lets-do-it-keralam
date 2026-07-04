// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/location_service.dart';

class DonorSearchCard extends StatefulWidget {
  final Function(String? state, String? district, String? constituency, String? panchayat)
  onLocationChanged;
  final ValueChanged<String?> onBloodGroupFilterChanged;

  const DonorSearchCard({
    super.key,
    required this.onLocationChanged,
    required this.onBloodGroupFilterChanged,
  });

  @override
  State<DonorSearchCard> createState() => _DonorSearchCardState();
}

class _DonorSearchCardState extends State<DonorSearchCard> {
  String? _selectedState;
  String? _selectedDistrict;
  String? _selectedConstituency;
  String? _selectedPanchayat;
  String? _selectedBloodGroup;

  final List<String> _bloodGroups = [
    'A+',
    'A-',
    'B+',
    'B-',
    'O+',
    'O-',
    'AB+',
    'AB-',
  ];

  bool get _hasActiveFilters =>
      _selectedState != null ||
      _selectedDistrict != null ||
      _selectedConstituency != null ||
      _selectedPanchayat != null ||
      _selectedBloodGroup != null;

  void _clearAllFilters() {
    setState(() {
      _selectedState = null;
      _selectedDistrict = null;
      _selectedConstituency = null;
      _selectedPanchayat = null;
      _selectedBloodGroup = null;
    });
    widget.onLocationChanged(null, null, null, null);
    widget.onBloodGroupFilterChanged(null);
  }

  void _onBloodGroupChipTapped(String group) {
    setState(() {
      if (_selectedBloodGroup == group) {
        _selectedBloodGroup = null; // Clear filter
      } else {
        _selectedBloodGroup = group;
      }
    });
    widget.onBloodGroupFilterChanged(_selectedBloodGroup);
  }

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
              if (_hasActiveFilters)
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
                  onPressed: _clearAllFilters,
                  icon: const Icon(Icons.refresh_rounded, size: 15),
                  label: const Text(
                    "Clear All",
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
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
                  value: _selectedState,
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
                  items: LocationService.locations.keys.map((state) {
                    return DropdownMenuItem<String>(
                      value: state,
                      child: Text(state, overflow: TextOverflow.ellipsis),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedState = value;
                      _selectedDistrict = null;
                      _selectedConstituency = null;
                      _selectedPanchayat = null;
                    });
                    widget.onLocationChanged(
                      _selectedState,
                      _selectedDistrict,
                      _selectedConstituency,
                      _selectedPanchayat,
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),

              // District Dropdown
              Expanded(
                child: GestureDetector(
                  onTap: _selectedState == null
                      ? () {
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Select State for choosing district",
                                style: AppTextStyles.cardBodySelected.copyWith(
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
                    absorbing: _selectedState == null,
                    child: DropdownButtonFormField<String>(
                      value: _selectedDistrict,
                      isExpanded: true,
                      style: AppTextStyles.cardBodyUnselected.copyWith(
                        color: AppColors.textDark,
                        fontSize: 13,
                      ),
                      decoration: _buildDropdownDecoration(
                        "District",
                        Icons.location_city_outlined,
                      ),
                      dropdownColor: Colors.white,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.textMedium,
                        size: 20,
                      ),
                      items: _selectedState == null
                          ? null
                          : LocationService.locations[_selectedState]!.keys.map((district) {
                              return DropdownMenuItem<String>(
                                value: district,
                                child: Text(
                                  district,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              );
                            }).toList(),
                      onChanged: _selectedState == null
                          ? null
                          : (value) {
                              setState(() {
                                _selectedDistrict = value;
                                _selectedConstituency = null;
                                _selectedPanchayat = null;
                              });
                              widget.onLocationChanged(
                                _selectedState,
                                _selectedDistrict,
                                _selectedConstituency,
                                _selectedPanchayat,
                              );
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
                  onTap: _selectedDistrict == null
                      ? () {
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Select District for choosing constituency",
                                style: AppTextStyles.cardBodySelected.copyWith(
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
                    absorbing: _selectedDistrict == null,
                    child: DropdownButtonFormField<String>(
                      value: _selectedConstituency,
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
                      items: _selectedDistrict == null
                          ? null
                          : LocationService.locations[_selectedState]![_selectedDistrict]!.keys.map((constituency) {
                              return DropdownMenuItem<String>(
                                value: constituency,
                                child: Text(constituency, overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                      onChanged: _selectedDistrict == null
                          ? null
                          : (value) {
                              setState(() {
                                _selectedConstituency = value;
                                _selectedPanchayat = null;
                              });
                              widget.onLocationChanged(
                                _selectedState,
                                _selectedDistrict,
                                _selectedConstituency,
                                _selectedPanchayat,
                              );
                            },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),

              // Panchayat Dropdown
              Expanded(
                child: GestureDetector(
                  onTap: _selectedConstituency == null
                      ? () {
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                "Select Constituency for choosing panchayat",
                                style: AppTextStyles.cardBodySelected.copyWith(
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
                    absorbing: _selectedConstituency == null,
                    child: DropdownButtonFormField<String>(
                      value: _selectedPanchayat,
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
                      items: _selectedConstituency == null
                          ? null
                          : LocationService.locations[_selectedState]![_selectedDistrict]![_selectedConstituency]!.map((panchayat) {
                              return DropdownMenuItem<String>(
                                value: panchayat,
                                child: Text(panchayat, overflow: TextOverflow.ellipsis),
                              );
                            }).toList(),
                      onChanged: _selectedConstituency == null
                          ? null
                          : (value) {
                              setState(() {
                                _selectedPanchayat = value;
                              });
                              widget.onLocationChanged(
                                _selectedState,
                                _selectedDistrict,
                                _selectedConstituency,
                                _selectedPanchayat,
                              );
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
              separatorBuilder: (context, index) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final group = _bloodGroups[index];
                final bool isSelected = _selectedBloodGroup == group;

                return GestureDetector(
                  onTap: () => _onBloodGroupChipTapped(group),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      gradient: isSelected ? AppColors.darkBloodGradient : null,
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
                                color: AppColors.deepBloodRed.withOpacity(0.2),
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
                        color: isSelected ? Colors.white : AppColors.textDark,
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
  }
}
