// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/location_service.dart';
import '../bloc/emergency_request_bloc.dart';
import '../bloc/emergency_request_event.dart';
import '../bloc/emergency_request_state.dart';

class EmergencyRequestScreen extends StatefulWidget {
  const EmergencyRequestScreen({super.key});

  @override
  State<EmergencyRequestScreen> createState() => _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState extends State<EmergencyRequestScreen> {
  final _formKey = GlobalKey<FormState>();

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

  void _submitForm(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();
    context.read<EmergencyRequestBloc>().add(SubmitEmergencyRequest());
  }

  InputDecoration _buildInputDecoration(String hint, IconData prefixIcon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.cardBodyUnselected.copyWith(
        color: AppColors.textLight,
        fontSize: 13,
      ),
      prefixIcon: Icon(prefixIcon, color: AppColors.textMedium),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.creamAccent, width: 1.0),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.deepBloodRed, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.0),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.deepBloodRed, width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => EmergencyRequestBloc(),
      child: BlocConsumer<EmergencyRequestBloc, EmergencyRequestState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context
                .read<EmergencyRequestBloc>()
                .add(ClearEmergencyRequestError());
          }
          if (state.successRequest != null) {
            Navigator.of(context).pop(state.successRequest!.toMap());
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content:
                    const Text("Emergency request successfully broadcasted!"),
                backgroundColor: const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          }
        },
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
                "Emergency Request",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Info Banner Card
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: AppColors.softRose.withOpacity(0.3),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppColors.softRose,
                            width: 1.2,
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.campaign_rounded,
                              color: AppColors.deepBloodRed,
                              size: 32,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Broadcast Alert",
                                    style: AppTextStyles.cardTitleUnselected
                                        .copyWith(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.darkCrimson,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    "Your request will be sent to all nearby verified donors matching your blood group.",
                                    style: AppTextStyles.cardBodyUnselected
                                        .copyWith(
                                      fontSize: 11,
                                      color: AppColors.textMedium,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Location Cascading Dropdowns
                      Text(
                        "Location Details",
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // State Dropdown
                      DropdownButtonFormField<String>(
                        value: state.selectedState,
                        dropdownColor: Colors.white,
                        decoration: _buildInputDecoration(
                          "Select State",
                          Icons.map_outlined,
                        ),
                        items: LocationService.locations.keys.map((stateVal) {
                          return DropdownMenuItem<String>(
                            value: stateVal,
                            child: Text(
                              stateVal,
                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                fontSize: 13,
                                color: AppColors.textDark,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          context
                              .read<EmergencyRequestBloc>()
                              .add(ChangeState(value));
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please select a state";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      // District Dropdown wrapped with click feedback
                      GestureDetector(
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
                            dropdownColor: Colors.white,
                            decoration: _buildInputDecoration(
                              state.selectedState == null
                                  ? "Select State first"
                                  : "Select District",
                              Icons.location_city_outlined,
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
                                        style: AppTextStyles.cardBodyUnselected
                                            .copyWith(
                                          fontSize: 13,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedState == null
                                ? null
                                : (value) {
                                    context
                                        .read<EmergencyRequestBloc>()
                                        .add(ChangeDistrict(value));
                                  },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please select a district";
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Constituency Dropdown wrapped with click feedback
                      GestureDetector(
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
                            dropdownColor: Colors.white,
                            decoration: _buildInputDecoration(
                              state.selectedDistrict == null
                                  ? "Select District first"
                                  : "Select Constituency / City",
                              Icons.location_on_outlined,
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
                                        style: AppTextStyles.cardBodyUnselected
                                            .copyWith(
                                          fontSize: 13,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedDistrict == null
                                ? null
                                : (value) {
                                    context
                                        .read<EmergencyRequestBloc>()
                                        .add(ChangeConstituency(value));
                                  },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please select a constituency";
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Panchayat Dropdown wrapped with click feedback
                      GestureDetector(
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
                            dropdownColor: Colors.white,
                            decoration: _buildInputDecoration(
                              state.selectedConstituency == null
                                  ? "Select Constituency first"
                                  : "Select Panchayat",
                              Icons.pin_drop_outlined,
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
                                        style: AppTextStyles.cardBodyUnselected
                                            .copyWith(
                                          fontSize: 13,
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedConstituency == null
                                ? null
                                : (value) {
                                    context
                                        .read<EmergencyRequestBloc>()
                                        .add(ChangePanchayat(value));
                                  },
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return "Please select a panchayat";
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // Blood Group dropdown
                      Text(
                        "Blood Group Required",
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: state.selectedBloodGroup,
                        dropdownColor: Colors.white,
                        decoration: _buildInputDecoration(
                          "Select Blood Group",
                          Icons.water_drop_rounded,
                        ),
                        items: _bloodGroups.map((group) {
                          return DropdownMenuItem(
                            value: group,
                            child: Text(
                              group,
                              style: AppTextStyles.cardTitleUnselected.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          context
                              .read<EmergencyRequestBloc>()
                              .add(ChangeBloodGroup(val));
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please select blood group";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),

                      // Units dropdown
                      Text(
                        "Required Units",
                        style: AppTextStyles.cardBodyUnselected.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        value: state.unitsNeeded,
                        dropdownColor: Colors.white,
                        decoration: _buildInputDecoration(
                          "Units Required",
                          Icons.inventory_rounded,
                        ),
                        items: List.generate(10, (index) => index + 1)
                            .map((unit) {
                          return DropdownMenuItem(
                            value: unit,
                            child: Text(
                              "$unit Unit${unit > 1 ? 's' : ''}",
                              style: AppTextStyles.cardTitleUnselected.copyWith(
                                fontSize: 13,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (val) {
                          context
                              .read<EmergencyRequestBloc>()
                              .add(ChangeUnits(val));
                        },
                        validator: (value) {
                          if (value == null) {
                            return "Please select required units";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 48),

                      // Submit Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepBloodRed,
                            foregroundColor: AppColors.creamBackground,
                            elevation: 6,
                            shadowColor:
                                AppColors.deepBloodRed.withOpacity(0.4),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: state.isSaving
                              ? null
                              : () => _submitForm(context),
                          child: state.isSaving
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor:
                                        AlwaysStoppedAnimation(Colors.white),
                                  ),
                                )
                              : Text(
                                  "BROADCAST EMERGENCY REQUEST",
                                  style:
                                      AppTextStyles.primaryButtonText.copyWith(
                                    fontSize: 14,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                        ),
                      ),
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
