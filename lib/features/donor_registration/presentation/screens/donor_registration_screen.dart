// ignore_for_file: deprecated_member_use

import 'package:blood_group/features/home/presentation/widgets/recent_donation_warning_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/location_service.dart';
import '../../data/models/donor_model.dart';
import '../widgets/blood_group_grid.dart';
import '../widgets/text_field_label.dart';
import 'package:blood_group/features/dashboard/presentation/screens/main_dashboard_screen.dart';
import '../bloc/donor_registration_bloc.dart';
import '../bloc/donor_registration_event.dart';
import '../bloc/donor_registration_state.dart';

class DonorRegistrationScreen extends StatefulWidget {
  final bool isTab;

  const DonorRegistrationScreen({super.key, this.isTab = false});

  @override
  State<DonorRegistrationScreen> createState() =>
      _DonorRegistrationScreenState();
}

class _DonorRegistrationScreenState extends State<DonorRegistrationScreen> {
  final _formKey = GlobalKey<FormState>();

  // Form controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, DateTime? currentDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: currentDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.deepBloodRed,
              onPrimary: AppColors.creamBackground,
              onSurface: AppColors.textDark,
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.deepBloodRed,
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != currentDate && mounted) {
      context.read<DonorRegistrationBloc>().add(ChangeLastDonationDate(picked));
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Never or N/A";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  void _submitForm(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    context.read<DonorRegistrationBloc>().add(
          SubmitDonorRegistration(
            name: _nameController.text,
            age: _ageController.text,
            phone: _phoneController.text,
            email: _emailController.text,
          ),
        );
  }

  InputDecoration _buildInputDecoration(String hint, IconData prefixIcon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.screenSubtitle.copyWith(
        color: AppColors.textLight,
        fontSize: 14,
      ),
      prefixIcon: Icon(prefixIcon, color: AppColors.textMedium),
      filled: true,
      fillColor: AppColors.creamCard,
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.creamAccent, width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.deepBloodRed, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: AppColors.deepBloodRed, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => DonorRegistrationBloc(),
      child: BlocConsumer<DonorRegistrationBloc, DonorRegistrationState>(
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
                .read<DonorRegistrationBloc>()
                .add(ClearDonorRegistrationError());
          }
          if (state.registeredDonor != null) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (_) =>
                    MainDashboardScreen(donor: state.registeredDonor),
              ),
              (route) => false,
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
              leading: widget.isTab
                  ? null
                  : IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.darkCrimson,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
              automaticallyImplyLeading: !widget.isTab,
              title: Text(
                "Donor Details Form",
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name field
                      const TextFieldLabel(text: "Full Name"),
                      TextFormField(
                        controller: _nameController,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter your name";
                          }
                          return null;
                        },
                        style: AppTextStyles.screenSubtitle.copyWith(
                          color: AppColors.textDark,
                        ),
                        decoration: _buildInputDecoration(
                          "Enter your full name",
                          Icons.person_outline,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Age field
                      const TextFieldLabel(text: "Age"),
                      TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please enter your age";
                          }
                          final parsed = int.tryParse(value);
                          if (parsed == null || parsed < 18 || parsed > 75) {
                            return "Age must be between 18 and 75 to donate";
                          }
                          return null;
                        },
                        style: AppTextStyles.screenSubtitle.copyWith(
                          color: AppColors.textDark,
                        ),
                        decoration: _buildInputDecoration(
                          "Must be 18+",
                          Icons.cake_outlined,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Contact number field
                      const TextFieldLabel(text: "Contact Number"),
                      TextFormField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return "Please enter phone number";
                          }
                          if (value.trim().length < 8) {
                            return "Enter a valid phone number";
                          }
                          return null;
                        },
                        style: AppTextStyles.screenSubtitle.copyWith(
                          color: AppColors.textDark,
                        ),
                        decoration: _buildInputDecoration(
                          "Mobile/Phone number",
                          Icons.phone_outlined,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Email Address
                      const TextFieldLabel(text: "Email Address (Optional)"),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: AppTextStyles.screenSubtitle.copyWith(
                          color: AppColors.textDark,
                        ),
                        decoration: _buildInputDecoration(
                          "e.g. name@example.com",
                          Icons.mail_outline,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Location fields (State -> District -> Constituency -> Panchayat)
                      const TextFieldLabel(text: "State"),
                      DropdownButtonFormField<String>(
                        value: state.selectedState,
                        style: AppTextStyles.screenSubtitle.copyWith(
                          color: AppColors.textDark,
                        ),
                        decoration: _buildInputDecoration(
                          "Select State",
                          Icons.map_outlined,
                        ),
                        dropdownColor: AppColors.creamCard,
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: AppColors.textMedium,
                        ),
                        items: LocationService.locations.keys.map((stateVal) {
                          return DropdownMenuItem<String>(
                            value: stateVal,
                            child: Text(
                              stateVal,
                              style: AppTextStyles.screenSubtitle.copyWith(
                                color: AppColors.textDark,
                              ),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          context
                              .read<DonorRegistrationBloc>()
                              .add(ChangeState(value));
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return "Please select a state";
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),

                      const TextFieldLabel(text: "District"),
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
                            style: AppTextStyles.screenSubtitle.copyWith(
                              color: AppColors.textDark,
                            ),
                            decoration: _buildInputDecoration(
                              state.selectedState == null
                                  ? "Select State first"
                                  : "Select District",
                              Icons.location_city_outlined,
                            ),
                            dropdownColor: AppColors.creamCard,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textMedium,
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
                                        style: AppTextStyles.screenSubtitle
                                            .copyWith(
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedState == null
                                ? null
                                : (value) {
                                    context
                                        .read<DonorRegistrationBloc>()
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
                      const SizedBox(height: 20),

                      const TextFieldLabel(text: "Constituency / City"),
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
                            style: AppTextStyles.screenSubtitle.copyWith(
                              color: AppColors.textDark,
                            ),
                            decoration: _buildInputDecoration(
                              state.selectedDistrict == null
                                  ? "Select District first"
                                  : "Select Constituency / City",
                              Icons.location_on_outlined,
                            ),
                            dropdownColor: AppColors.creamCard,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textMedium,
                            ),
                            items: state.selectedDistrict == null
                                ? null
                                : LocationService
                                    .locations[state.selectedState]![
                                        state.selectedDistrict]!
                                    .keys
                                    .map((constituencyVal) {
                                    return DropdownMenuItem<String>(
                                      value: constituencyVal,
                                      child: Text(
                                        constituencyVal,
                                        style: AppTextStyles.screenSubtitle
                                            .copyWith(
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedDistrict == null
                                ? null
                                : (value) {
                                    context
                                        .read<DonorRegistrationBloc>()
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
                      const SizedBox(height: 20),

                      const TextFieldLabel(text: "Panchayat"),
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
                            style: AppTextStyles.screenSubtitle.copyWith(
                              color: AppColors.textDark,
                            ),
                            decoration: _buildInputDecoration(
                              state.selectedConstituency == null
                                  ? "Select Constituency first"
                                  : "Select Panchayat",
                              Icons.pin_drop_outlined,
                            ),
                            dropdownColor: AppColors.creamCard,
                            icon: const Icon(
                              Icons.arrow_drop_down,
                              color: AppColors.textMedium,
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
                                        style: AppTextStyles.screenSubtitle
                                            .copyWith(
                                          color: AppColors.textDark,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                            onChanged: state.selectedConstituency == null
                                ? null
                                : (value) {
                                    context
                                        .read<DonorRegistrationBloc>()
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
                      const SizedBox(height: 28),

                      // Blood Group Selector Grid
                      const TextFieldLabel(text: "Select Blood Group"),
                      const SizedBox(height: 8),
                      Center(
                        child: BloodGroupGrid(
                          selectedGroup: state.selectedBloodGroup,
                          onChanged: (group) {
                            context
                                .read<DonorRegistrationBloc>()
                                .add(ChangeBloodGroup(group));
                          },
                        ),
                      ),
                      const SizedBox(height: 28),

                      // Have you donated blood before question
                      const TextFieldLabel(
                          text: "Have you donated blood before?"),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _buildRadioOption("Yes", state.hasDonatedBefore, () {
                            context
                                .read<DonorRegistrationBloc>()
                                .add(ChangeDonationStatus(true));
                          }),
                          const SizedBox(width: 32),
                          _buildRadioOption("No", !state.hasDonatedBefore, () {
                            context
                                .read<DonorRegistrationBloc>()
                                .add(ChangeDonationStatus(false));
                          }),
                        ],
                      ),
                      const SizedBox(height: 28),

                      if (state.hasDonatedBefore) ...[
                        // Last Donation Date
                        const TextFieldLabel(text: "Last Donation Date"),
                        const SizedBox(height: 8),
                        InkWell(
                          onTap: () =>
                              _selectDate(context, state.lastDonationDate),
                          borderRadius: BorderRadius.circular(16),
                          child: Ink(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 16,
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
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today_outlined,
                                      color: AppColors.deepBloodRed,
                                    ),
                                    const SizedBox(width: 12),
                                    Text(
                                      state.lastDonationDate == null
                                          ? "Tap to select date"
                                          : _formatDate(state.lastDonationDate),
                                      style:
                                          AppTextStyles.screenSubtitle.copyWith(
                                        color: state.lastDonationDate == null
                                            ? AppColors.textLight
                                            : AppColors.textDark,
                                        fontWeight:
                                            state.lastDonationDate == null
                                                ? FontWeight.normal
                                                : FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                const Icon(
                                  Icons.arrow_drop_down,
                                  color: AppColors.textMedium,
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 28),
                      ],

                      // Availability Switch card
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Available to Donate Now",
                                    style: AppTextStyles.cardTitleUnselected
                                        .copyWith(
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "Toggle off if you are temporarily unavailable.",
                                    style: AppTextStyles.cardBodyUnselected
                                        .copyWith(
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Switch.adaptive(
                              value: state.isAvailable,
                              activeColor: AppColors.deepBloodRed,
                              activeTrackColor: AppColors.softRose,
                              inactiveThumbColor: AppColors.textLight,
                              inactiveTrackColor: AppColors.creamAccent,
                              onChanged: (val) {
                                context
                                    .read<DonorRegistrationBloc>()
                                    .add(ChangeAvailability(val));
                              },
                            ),
                          ],
                        ),
                      ),
                      // Calculate and show recency warning if applicable
                      if (state.hasDonatedBefore) ...[
                        () {
                          bool hasDonatedRecently = false;
                          int remainingDays = 0;
                          if (state.lastDonationDate != null) {
                            final today = DateTime(
                              DateTime.now().year,
                              DateTime.now().month,
                              DateTime.now().day,
                            );
                            final donationDate = DateTime(
                              state.lastDonationDate!.year,
                              state.lastDonationDate!.month,
                              state.lastDonationDate!.day,
                            );
                            final difference =
                                today.difference(donationDate).inDays;
                            if (difference < 90) {
                              hasDonatedRecently = true;
                              remainingDays = 90 - difference;
                            }
                          }
                          if (state.isAvailable && hasDonatedRecently) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 12.0),
                              child: RecentDonationWarningBanner(
                                remainingDays: remainingDays,
                              ),
                            );
                          }
                          return const SizedBox.shrink();
                        }(),
                      ],
                      const SizedBox(height: 40),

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
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                              : Text(
                                  'REGISTER AS DONOR',
                                  style: AppTextStyles.primaryButtonText,
                                ),
                        ),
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

  Widget _buildRadioOption(String label, bool isSelected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color:
                    isSelected ? AppColors.deepBloodRed : AppColors.textMedium,
                width: 2,
              ),
              color: Colors.transparent,
            ),
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 150),
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isSelected
                      ? AppColors.deepBloodRed
                      : Colors.transparent,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: AppTextStyles.cardTitleUnselected.copyWith(
              fontSize: 14,
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
