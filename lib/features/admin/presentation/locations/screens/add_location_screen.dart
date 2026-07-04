import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/core/services/location_service.dart';
import 'package:blood_group/features/admin/presentation/locations/widgets/registered_locations_list.dart';
import 'package:blood_group/features/admin/presentation/locations/widgets/location_form_fields.dart';
import 'package:blood_group/features/admin/presentation/locations/widgets/themed_snackbar.dart';
import 'package:blood_group/features/admin/presentation/locations/bloc/location_bloc.dart';
import 'package:blood_group/features/admin/presentation/locations/bloc/location_event.dart';
import 'package:blood_group/features/admin/presentation/locations/bloc/location_state.dart';

class AddLocationScreen extends StatelessWidget {
  const AddLocationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<LocationBloc>(
      create: (context) => LocationBloc(),
      child: const AddLocationView(),
    );
  }
}

class AddLocationView extends StatefulWidget {
  const AddLocationView({super.key});

  @override
  State<AddLocationView> createState() => _AddLocationViewState();
}

class _AddLocationViewState extends State<AddLocationView> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _customStateController = TextEditingController();
  final TextEditingController _customDistrictController =
      TextEditingController();
  final TextEditingController _customConstituencyController =
      TextEditingController();
  final TextEditingController _panchayatController = TextEditingController();

  @override
  void dispose() {
    _customStateController.dispose();
    _customDistrictController.dispose();
    _customConstituencyController.dispose();
    _panchayatController.dispose();
    super.dispose();
  }

  void _deleteLocationHierarchy(
    BuildContext context, {
    required String stateName,
    String? district,
    String? constituency,
    String? panchayat,
  }) async {
    String type = "State";
    String pathStr = stateName;
    String warningSuffix =
        "\n\nThis will also delete all districts, constituencies, and panchayats under this state.";

    if (district != null) {
      type = "District";
      pathStr = "$stateName ➔ $district";
      warningSuffix =
          "\n\nThis will also delete all constituencies and panchayats under this district.";
    }
    if (constituency != null) {
      type = "Constituency";
      pathStr = "$stateName ➔ $district ➔ $constituency";
      warningSuffix =
          "\n\nThis will also delete all panchayats under this constituency.";
    }
    if (panchayat != null) {
      type = "Panchayat";
      pathStr = "$stateName ➔ $district ➔ $constituency ➔ $panchayat";
      warningSuffix = "";
    }

    final locationBloc = context.read<LocationBloc>();

    await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => BlocProvider.value(
        value: locationBloc,
        child: BlocConsumer<LocationBloc, LocationState>(
          listener: (consumerContext, locationState) {
            if (locationState.successMessage != null &&
                locationState.successMessage!.toLowerCase().contains(
                  "deleted",
                )) {
              Navigator.pop(dialogContext, true);
            }
          },
          builder: (builderContext, locationState) {
            return AlertDialog(
              backgroundColor: AppColors.creamCard,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              title: Text(
                "Delete $type",
                style: AppTextStyles.cardTitleUnselected.copyWith(
                  color: AppColors.darkCrimson,
                ),
              ),
              content: Text(
                "Are you sure you want to delete the $type:\n\n$pathStr?$warningSuffix",
                style: AppTextStyles.cardBodyUnselected.copyWith(
                  color: AppColors.textDark,
                ),
              ),
              actions: [
                TextButton(
                  onPressed: locationState.isDeleting
                      ? null
                      : () => Navigator.pop(dialogContext, false),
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
                  onPressed: locationState.isDeleting
                      ? null
                      : () {
                          builderContext.read<LocationBloc>().add(
                            DeleteLocationHierarchyEvent(
                              state: stateName,
                              district: district,
                              constituency: constituency,
                              panchayat: panchayat,
                            ),
                          );
                        },
                  child: locationState.isDeleting
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.0,
                            valueColor: AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : Text(
                          "Delete",
                          style: AppTextStyles.primaryButtonText.copyWith(
                            fontSize: 14,
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _saveLocation(BuildContext context, LocationState state) {
    if (!_formKey.currentState!.validate()) return;

    final String stateVal = state.isCustomState
        ? _customStateController.text.trim()
        : (state.selectedState ?? '');
    final String districtVal = (state.isCustomState || state.isCustomDistrict)
        ? _customDistrictController.text.trim()
        : (state.selectedDistrict ?? '');
    final String constituencyVal =
        (state.isCustomState ||
            state.isCustomDistrict ||
            state.isCustomConstituency)
        ? _customConstituencyController.text.trim()
        : (state.selectedConstituency ?? '');
    final String panchayatVal =
        (state.isCustomState ||
            state.isCustomDistrict ||
            state.isCustomConstituency ||
            state.isCustomPanchayat)
        ? _panchayatController.text.trim()
        : (state.selectedPanchayat ?? '');

    if (stateVal.isEmpty ||
        districtVal.isEmpty ||
        constituencyVal.isEmpty ||
        panchayatVal.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "All location fields (State, District, Constituency, Panchayat) are required.",
          ),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (!state.isCustomPanchayat) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "Location '$panchayatVal' is already added. Please switch to 'Add custom' to add a new one.",
          ),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Check if combination already exists
    final locations = LocationService.locations;
    final existingPanchayats =
        locations[stateVal]?[districtVal]?[constituencyVal] ?? [];
    if (existingPanchayats.any(
      (p) => p.toLowerCase() == panchayatVal.toLowerCase(),
    )) {
      ThemedSnackBar.show(
        context,
        "Location '$panchayatVal' is already added in $constituencyVal, $districtVal, $stateVal!",
        isSuccess: false,
        isWarning: true,
      );
      return;
    }

    context.read<LocationBloc>().add(
      SaveLocationEntry(
        state: stateVal,
        district: districtVal,
        constituency: constituencyVal,
        panchayat: panchayatVal,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<LocationBloc, LocationState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          final isWarning = state.errorMessage!.contains("first");
          ThemedSnackBar.show(
            context,
            state.errorMessage!,
            isSuccess: false,
            isWarning: isWarning,
          );
          context.read<LocationBloc>().add(ClearStatusMessages());
        }
        if (state.successMessage != null) {
          ThemedSnackBar.show(
            context,
            state.successMessage!,
            isSuccess: true,
            isWarning: false,
          );
          // Clear custom text fields on successful save
          _panchayatController.clear();
          _customStateController.clear();
          _customDistrictController.clear();
          _customConstituencyController.clear();
          context.read<LocationBloc>().add(ClearStatusMessages());
        }
      },
      builder: (context, state) {
        final Map<String, Map<String, Map<String, List<String>>>> locations =
            LocationService.locations;

        final bool hasCustom =
            state.isCustomState ||
            state.isCustomDistrict ||
            state.isCustomConstituency ||
            !state.isCustomPanchayat;

        return PopScope(
          canPop: !hasCustom,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
            _panchayatController.clear();
            _customStateController.clear();
            _customDistrictController.clear();
            _customConstituencyController.clear();
            context.read<LocationBloc>().add(ResetCustomToggles());
          },
          child: Scaffold(
            backgroundColor: AppColors.creamBackground,
            appBar: AppBar(
              systemOverlayStyle: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              ),
              backgroundColor: AppColors.creamBackground,
              elevation: 0,
              scrolledUnderElevation: 0,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: AppColors.darkCrimson,
                ),
                onPressed: () {
                  if (hasCustom) {
                    _panchayatController.clear();
                    _customStateController.clear();
                    _customDistrictController.clear();
                    _customConstituencyController.clear();
                    context.read<LocationBloc>().add(ResetCustomToggles());
                  } else {
                    Navigator.pop(context);
                  }
                },
              ),
              title: Text(
                "Location Management",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 20),
              ),
              centerTitle: true,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Add Custom Location Entry",
                        style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "Extend the geographical locations database. You can select existing parents or type new ones.",
                        style: AppTextStyles.screenSubtitle,
                      ),
                      const SizedBox(height: 28),

                      // STATE FIELD
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "State",
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          TextButton(
                            style: TextButton.styleFrom(
                              foregroundColor: AppColors.deepBloodRed,
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                            ),
                            onPressed: () {
                              context.read<LocationBloc>().add(
                                ToggleCustomState(),
                              );
                            },
                            child: Text(
                              state.isCustomState
                                  ? "Choose existing"
                                  : "Add custom",
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      state.isCustomState
                          ? CommonLocationTextField(
                              controller: _customStateController,
                              hintText: "Enter state name",
                              prefixIcon: Icons.map_outlined,
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return "State name is required";
                                }
                                return null;
                              },
                            )
                          : CommonLocationDropdown(
                              value: state.selectedState,
                              hintText: "Select State",
                              prefixIcon: Icons.map_outlined,
                              items: locations.keys.toList(),
                              onChanged: (val) {
                                context.read<LocationBloc>().add(
                                  ChangeStateSelection(val),
                                );
                              },
                              validator: (val) {
                                if (!state.isCustomState &&
                                    (val == null || val.isEmpty)) {
                                  return "Please select a state";
                                }
                                return null;
                              },
                            ),
                      const SizedBox(height: 20),

                      // DISTRICT FIELD
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "District",
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          if (!state.isCustomState)
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.deepBloodRed,
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                              ),
                              onPressed: () {
                                context.read<LocationBloc>().add(
                                  ToggleCustomDistrict(),
                                );
                              },
                              child: Text(
                                state.isCustomDistrict
                                    ? "Choose existing"
                                    : "Add custom",
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      (state.isCustomState || state.isCustomDistrict)
                          ? CommonLocationTextField(
                              controller: _customDistrictController,
                              hintText: "Enter district name",
                              prefixIcon: Icons.location_city_outlined,
                              validator: (val) {
                                final bool currentHasState = state.isCustomState
                                    ? _customStateController.text
                                          .trim()
                                          .isNotEmpty
                                    : (state.selectedState != null &&
                                          state.selectedState!.isNotEmpty);
                                if (!currentHasState) {
                                  return null;
                                }
                                if (val == null || val.trim().isEmpty) {
                                  return "District name is required";
                                }
                                return null;
                              },
                            )
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (state.selectedState == null ||
                                    state.selectedState!.isEmpty) {
                                  debugPrint(
                                    "AddLocationScreen: District tapped but State is null/empty",
                                  );
                                  context.read<LocationBloc>().add(
                                    ChangeDistrictSelection(null),
                                  );
                                }
                              },
                              child: AbsorbPointer(
                                absorbing:
                                    state.selectedState == null ||
                                    state.selectedState!.isEmpty,
                                child: CommonLocationDropdown(
                                  value: state.selectedDistrict,
                                  hintText:
                                      (state.selectedState == null ||
                                          state.selectedState!.isEmpty)
                                      ? "Select State first"
                                      : "Select District",
                                  prefixIcon: Icons.location_city_outlined,
                                  items:
                                      (state.selectedState == null ||
                                          state.selectedState!.isEmpty)
                                      ? null
                                      : locations[state.selectedState]!.keys
                                            .toList(),
                                  onChanged: (val) {
                                    context.read<LocationBloc>().add(
                                      ChangeDistrictSelection(val),
                                    );
                                  },
                                  validator: (val) {
                                    final bool currentHasState =
                                        state.isCustomState
                                        ? _customStateController.text
                                              .trim()
                                              .isNotEmpty
                                        : (state.selectedState != null &&
                                              state.selectedState!.isNotEmpty);
                                    if (!currentHasState) {
                                      return null;
                                    }
                                    if (!state.isCustomDistrict &&
                                        (val == null || val.isEmpty)) {
                                      return "Please select a district";
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                      const SizedBox(height: 20),

                      // CONSTITUENCY FIELD
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Constituency / City",
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          if (!state.isCustomState && !state.isCustomDistrict)
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.deepBloodRed,
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                              ),
                              onPressed: () {
                                context.read<LocationBloc>().add(
                                  ToggleCustomConstituency(),
                                );
                              },
                              child: Text(
                                state.isCustomConstituency
                                    ? "Choose existing"
                                    : "Add custom",
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      (state.isCustomState ||
                              state.isCustomDistrict ||
                              state.isCustomConstituency)
                          ? CommonLocationTextField(
                              controller: _customConstituencyController,
                              hintText: "Enter constituency name",
                              prefixIcon: Icons.location_on_outlined,
                              validator: (val) {
                                final bool currentHasState = state.isCustomState
                                    ? _customStateController.text
                                          .trim()
                                          .isNotEmpty
                                    : (state.selectedState != null &&
                                          state.selectedState!.isNotEmpty);
                                final bool currentHasDistrict =
                                    (state.isCustomState ||
                                        state.isCustomDistrict)
                                    ? _customDistrictController.text
                                          .trim()
                                          .isNotEmpty
                                    : (state.selectedDistrict != null &&
                                          state.selectedDistrict!.isNotEmpty);
                                if (!currentHasState || !currentHasDistrict) {
                                  return null;
                                }
                                if (val == null || val.trim().isEmpty) {
                                  return "Constituency name is required";
                                }
                                return null;
                              },
                            )
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (state.selectedDistrict == null ||
                                    state.selectedDistrict!.isEmpty) {
                                  debugPrint(
                                    "AddLocationScreen: Constituency tapped but District is null/empty",
                                  );
                                  context.read<LocationBloc>().add(
                                    ChangeConstituencySelection(null),
                                  );
                                }
                              },
                              child: AbsorbPointer(
                                absorbing:
                                    state.selectedDistrict == null ||
                                    state.selectedDistrict!.isEmpty,
                                child: CommonLocationDropdown(
                                  value: state.selectedConstituency,
                                  hintText:
                                      (state.selectedDistrict == null ||
                                          state.selectedDistrict!.isEmpty)
                                      ? "Select District first"
                                      : "Select Constituency / City",
                                  prefixIcon: Icons.location_on_outlined,
                                  items:
                                      (state.selectedDistrict == null ||
                                          state.selectedDistrict!.isEmpty)
                                      ? null
                                      : locations[state.selectedState]![state
                                                .selectedDistrict]!
                                            .keys
                                            .toList(),
                                  onChanged: (val) {
                                    context.read<LocationBloc>().add(
                                      ChangeConstituencySelection(val),
                                    );
                                  },
                                  validator: (val) {
                                    final bool currentHasState =
                                        state.isCustomState
                                        ? _customStateController.text
                                              .trim()
                                              .isNotEmpty
                                        : (state.selectedState != null &&
                                              state.selectedState!.isNotEmpty);
                                    final bool currentHasDistrict =
                                        (state.isCustomState ||
                                            state.isCustomDistrict)
                                        ? _customDistrictController.text
                                              .trim()
                                              .isNotEmpty
                                        : (state.selectedDistrict != null &&
                                              state
                                                  .selectedDistrict!
                                                  .isNotEmpty);
                                    if (!currentHasState ||
                                        !currentHasDistrict) {
                                      return null;
                                    }
                                    if (!state.isCustomConstituency &&
                                        (val == null || val.isEmpty)) {
                                      return "Please select a constituency";
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                      const SizedBox(height: 20),

                      // PANCHAYAT FIELD
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Panchayat / Locality",
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          if (!state.isCustomState &&
                              !state.isCustomDistrict &&
                              !state.isCustomConstituency)
                            TextButton(
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.deepBloodRed,
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                              ),
                              onPressed: () {
                                context.read<LocationBloc>().add(
                                  ToggleCustomPanchayat(),
                                );
                              },
                              child: Text(
                                state.isCustomPanchayat
                                    ? "Choose existing"
                                    : "Add custom",
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      (state.isCustomState ||
                              state.isCustomDistrict ||
                              state.isCustomConstituency ||
                              state.isCustomPanchayat)
                          ? CommonLocationTextField(
                              controller: _panchayatController,
                              hintText: "Enter new Panchayat name",
                              prefixIcon: Icons.pin_drop_outlined,
                              validator: (val) {
                                final bool currentHasState = state.isCustomState
                                    ? _customStateController.text
                                          .trim()
                                          .isNotEmpty
                                    : (state.selectedState != null &&
                                          state.selectedState!.isNotEmpty);
                                final bool currentHasDistrict =
                                    (state.isCustomState ||
                                        state.isCustomDistrict)
                                    ? _customDistrictController.text
                                          .trim()
                                          .isNotEmpty
                                    : (state.selectedDistrict != null &&
                                          state.selectedDistrict!.isNotEmpty);
                                final bool currentHasConstituency =
                                    (state.isCustomState ||
                                        state.isCustomDistrict ||
                                        state.isCustomConstituency)
                                    ? _customConstituencyController.text
                                          .trim()
                                          .isNotEmpty
                                    : (state.selectedConstituency != null &&
                                          state
                                              .selectedConstituency!
                                              .isNotEmpty);
                                if (!currentHasState ||
                                    !currentHasDistrict ||
                                    !currentHasConstituency) {
                                  return null;
                                }
                                if (val == null || val.trim().isEmpty) {
                                  return "Panchayat name is required";
                                }

                                // Validate that it doesn't already exist
                                final String stateKey = state.isCustomState
                                    ? _customStateController.text.trim()
                                    : (state.selectedState ?? '');
                                final String districtKey =
                                    (state.isCustomState ||
                                        state.isCustomDistrict)
                                    ? _customDistrictController.text.trim()
                                    : (state.selectedDistrict ?? '');
                                final String constituencyKey =
                                    (state.isCustomState ||
                                        state.isCustomDistrict ||
                                        state.isCustomConstituency)
                                    ? _customConstituencyController.text.trim()
                                    : (state.selectedConstituency ?? '');
                                final existing =
                                    locations[stateKey]?[districtKey]?[constituencyKey] ??
                                    [];
                                if (existing.any(
                                  (p) =>
                                      p.toLowerCase() ==
                                      val.trim().toLowerCase(),
                                )) {
                                  return "This Panchayat is already added";
                                }
                                return null;
                              },
                            )
                          : GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (state.selectedConstituency == null ||
                                    state.selectedConstituency!.isEmpty) {
                                  debugPrint(
                                    "AddLocationScreen: Panchayat tapped but Constituency is null/empty",
                                  );
                                  context.read<LocationBloc>().add(
                                    ChangePanchayatSelection(null),
                                  );
                                }
                              },
                              child: AbsorbPointer(
                                absorbing:
                                    state.selectedConstituency == null ||
                                    state.selectedConstituency!.isEmpty,
                                child: CommonLocationDropdown(
                                  value: state.selectedPanchayat,
                                  hintText:
                                      (state.selectedConstituency == null ||
                                          state.selectedConstituency!.isEmpty)
                                      ? "Select Constituency first"
                                      : "Select Panchayat",
                                  prefixIcon: Icons.pin_drop_outlined,
                                  items:
                                      (state.selectedConstituency == null ||
                                          state.selectedConstituency!.isEmpty)
                                      ? null
                                      : locations[state.selectedState]![state
                                            .selectedDistrict]![state
                                            .selectedConstituency]!,
                                  onChanged: (val) {
                                    context.read<LocationBloc>().add(
                                      ChangePanchayatSelection(val),
                                    );
                                  },
                                  validator: (val) {
                                    final bool currentHasState =
                                        state.isCustomState
                                        ? _customStateController.text
                                              .trim()
                                              .isNotEmpty
                                        : (state.selectedState != null &&
                                              state.selectedState!.isNotEmpty);
                                    final bool currentHasDistrict =
                                        (state.isCustomState ||
                                            state.isCustomDistrict)
                                        ? _customDistrictController.text
                                              .trim()
                                              .isNotEmpty
                                        : (state.selectedDistrict != null &&
                                              state
                                                  .selectedDistrict!
                                                  .isNotEmpty);
                                    final bool currentHasConstituency =
                                        (state.isCustomState ||
                                            state.isCustomDistrict ||
                                            state.isCustomConstituency)
                                        ? _customConstituencyController.text
                                              .trim()
                                              .isNotEmpty
                                        : (state.selectedConstituency != null &&
                                              state
                                                  .selectedConstituency!
                                                  .isNotEmpty);
                                    if (!currentHasState ||
                                        !currentHasDistrict ||
                                        !currentHasConstituency) {
                                      return null;
                                    }
                                    if (val == null || val.isEmpty) {
                                      return "Please select a panchayat";
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                      const SizedBox(height: 36),

                      // Save Button
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.deepBloodRed,
                            foregroundColor: AppColors.creamBackground,
                            elevation: 4,
                            shadowColor: AppColors.deepBloodRed.withValues(
                              alpha: 0.3,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          onPressed: state.isSaving
                              ? null
                              : () => _saveLocation(context, state),
                          child: state.isSaving
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    valueColor: AlwaysStoppedAnimation(
                                      Colors.white,
                                    ),
                                  ),
                                )
                              : Text(
                                  "ADD LOCATION ENTRY",
                                  style: AppTextStyles.primaryButtonText
                                      .copyWith(
                                        fontSize: 14,
                                        letterSpacing: 0.8,
                                      ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 40),
                      const Divider(
                        color: AppColors.creamAccent,
                        thickness: 1.5,
                      ),
                      const SizedBox(height: 24),

                      RegisteredLocationsList(
                        items: _getLocationList(),
                        isLoading: state.isLoading,
                        isDeleting: state.isDeleting,
                        onDelete:
                            ({
                              required state,
                              district,
                              constituency,
                              panchayat,
                            }) {
                              _deleteLocationHierarchy(
                                context,
                                stateName: state,
                                district: district,
                                constituency: constituency,
                                panchayat: panchayat,
                              );
                            },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  List<LocationItem> _getLocationList() {
    final List<LocationItem> items = [];
    final locations = LocationService.locations;
    locations.forEach((state, districts) {
      districts.forEach((district, constituencies) {
        constituencies.forEach((constituency, panchayats) {
          for (final panchayat in panchayats) {
            items.add(
              LocationItem(
                state: state,
                district: district,
                constituency: constituency,
                panchayat: panchayat,
              ),
            );
          }
        });
      });
    });
    // Sort by State, District, Constituency, Panchayat
    items.sort((a, b) {
      int cmp = a.state.compareTo(b.state);
      if (cmp != 0) return cmp;
      cmp = a.district.compareTo(b.district);
      if (cmp != 0) return cmp;
      cmp = a.constituency.compareTo(b.constituency);
      if (cmp != 0) return cmp;
      return a.panchayat.compareTo(b.panchayat);
    });
    return items;
  }
}
