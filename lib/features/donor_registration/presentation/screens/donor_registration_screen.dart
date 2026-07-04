// ignore_for_file: deprecated_member_use

import 'dart:math';
import 'package:blood_group/features/home/presentation/widgets/recent_donation_warning_banner.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/location_service.dart';
import '../../../../core/services/donor_service.dart';
import '../../data/models/donor_model.dart';
import '../widgets/blood_group_grid.dart';
import '../widgets/text_field_label.dart';
import 'package:blood_group/features/dashboard/presentation/screens/main_dashboard_screen.dart';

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

  String? _selectedBloodGroup;
  DateTime? _lastDonationDate;
  bool _isAvailable = true;
  bool _isSaving = false;
  bool _hasDonatedBefore = false;

  final DonorService _donorService = DonorService();

  // Selected location values
  String? _selectedState;
  String? _selectedDistrict;
  String? _selectedConstituency;
  String? _selectedPanchayat;


  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.deepBloodRed, // header background color
              onPrimary: AppColors.creamBackground, // header text color
              onSurface: AppColors.textDark, // body text color
            ),
            textButtonTheme: TextButtonThemeData(
              style: TextButton.styleFrom(
                foregroundColor: AppColors.deepBloodRed, // button text color
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _lastDonationDate) {
      setState(() {
        _lastDonationDate = picked;
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Never or N/A";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedBloodGroup == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please select your blood group.',
            style: AppTextStyles.cardBodySelected.copyWith(
              color: AppColors.creamBackground,
            ),
          ),
          backgroundColor: AppColors.deepBloodRed,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    try {
      // Use the logged-in user's UID as the donor document ID
      final uid =
          FirebaseAuth.instance.currentUser?.uid ??
          Random().nextInt(9999).toString();

      final newDonor = DonorModel(
        donorId: uid,
        donorDisplayId: DonorModel.generateDisplayId(uid),
        name: _nameController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        age: int.parse(_ageController.text.trim()),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? 'Not provided'
            : _emailController.text.trim(),
        location: '$_selectedPanchayat, $_selectedConstituency, $_selectedDistrict, $_selectedState',
        lastDonationDate: _hasDonatedBefore ? _formatDate(_lastDonationDate) : "Never or N/A",
        isAvailable: _isAvailable,
        panchayat: _selectedPanchayat ?? '',
        constituency: _selectedConstituency ?? '',
        district: _selectedDistrict ?? '',
        state: _selectedState ?? '',
      );

      // Save to the 'donors' Firestore collection
      await _donorService.saveDonorProfile(newDonor);

      if (!mounted) return;

      // Navigate to dashboard, removing all previous routes
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => MainDashboardScreen(donor: newDonor)),
        (route) => false,
      );
    } catch (e) {
      debugPrint('\x1B[33m[DONOR REG ERROR] $e\x1B[0m');
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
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
                  value: _selectedState,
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
                  items: LocationService.locations.keys.map((state) {
                    return DropdownMenuItem<String>(
                      value: state,
                      child: Text(
                        state,
                        style: AppTextStyles.screenSubtitle.copyWith(
                          color: AppColors.textDark,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedState = value;
                      _selectedDistrict = null;
                      _selectedConstituency = null;
                      _selectedPanchayat = null;
                    });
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
                      style: AppTextStyles.screenSubtitle.copyWith(
                        color: AppColors.textDark,
                      ),
                      decoration: _buildInputDecoration(
                        _selectedState == null
                            ? "Select State first"
                            : "Select District",
                        Icons.location_city_outlined,
                      ),
                      dropdownColor: AppColors.creamCard,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.textMedium,
                      ),
                      items: _selectedState == null
                          ? null
                          : LocationService.locations[_selectedState]!.keys.map((district) {
                              return DropdownMenuItem<String>(
                                value: district,
                                child: Text(
                                  district,
                                  style: AppTextStyles.screenSubtitle.copyWith(
                                    color: AppColors.textDark,
                                  ),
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
                      style: AppTextStyles.screenSubtitle.copyWith(
                        color: AppColors.textDark,
                      ),
                      decoration: _buildInputDecoration(
                        _selectedDistrict == null
                            ? "Select District first"
                            : "Select Constituency / City",
                        Icons.location_on_outlined,
                      ),
                      dropdownColor: AppColors.creamCard,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.textMedium,
                      ),
                      items: _selectedDistrict == null
                          ? null
                          : LocationService.locations[_selectedState]![_selectedDistrict]!.keys.map((constituency) {
                              return DropdownMenuItem<String>(
                                value: constituency,
                                child: Text(
                                  constituency,
                                  style: AppTextStyles.screenSubtitle.copyWith(
                                    color: AppColors.textDark,
                                  ),
                                ),
                              );
                            }).toList(),
                      onChanged: _selectedDistrict == null
                          ? null
                          : (value) {
                              setState(() {
                                _selectedConstituency = value;
                                _selectedPanchayat = null;
                              });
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
                      style: AppTextStyles.screenSubtitle.copyWith(
                        color: AppColors.textDark,
                      ),
                      decoration: _buildInputDecoration(
                        _selectedConstituency == null
                            ? "Select Constituency first"
                            : "Select Panchayat",
                        Icons.pin_drop_outlined,
                      ),
                      dropdownColor: AppColors.creamCard,
                      icon: const Icon(
                        Icons.arrow_drop_down,
                        color: AppColors.textMedium,
                      ),
                      items: _selectedConstituency == null
                          ? null
                          : LocationService.locations[_selectedState]![_selectedDistrict]![_selectedConstituency]!.map((panchayat) {
                              return DropdownMenuItem<String>(
                                value: panchayat,
                                child: Text(
                                  panchayat,
                                  style: AppTextStyles.screenSubtitle.copyWith(
                                    color: AppColors.textDark,
                                  ),
                                ),
                              );
                            }).toList(),
                      onChanged: _selectedConstituency == null
                          ? null
                          : (value) {
                              setState(() {
                                _selectedPanchayat = value;
                              });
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
                    selectedGroup: _selectedBloodGroup,
                    onChanged: (group) {
                      setState(() {
                        _selectedBloodGroup = group;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 28),

                // Have you donated blood before question
                const TextFieldLabel(text: "Have you donated blood before?"),
                const SizedBox(height: 8),
                Row(
                  children: [
                    _buildRadioOption("Yes", _hasDonatedBefore, () {
                      setState(() {
                        _hasDonatedBefore = true;
                      });
                    }),
                    const SizedBox(width: 32),
                    _buildRadioOption("No", !_hasDonatedBefore, () {
                      setState(() {
                        _hasDonatedBefore = false;
                        _lastDonationDate = null; // Clear if choosing No
                      });
                    }),
                  ],
                ),
                const SizedBox(height: 28),

                if (_hasDonatedBefore) ...[
                  // Last Donation Date
                  const TextFieldLabel(text: "Last Donation Date"),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: () => _selectDate(context),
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
                                _lastDonationDate == null
                                    ? "Tap to select date"
                                    : _formatDate(_lastDonationDate),
                                style: AppTextStyles.screenSubtitle.copyWith(
                                  color: _lastDonationDate == null
                                      ? AppColors.textLight
                                      : AppColors.textDark,
                                  fontWeight: _lastDonationDate == null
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
                              style: AppTextStyles.cardTitleUnselected.copyWith(
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Toggle off if you are temporarily unavailable.",
                              style: AppTextStyles.cardBodyUnselected.copyWith(
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        value: _isAvailable,
                        activeColor: AppColors.deepBloodRed,
                        activeTrackColor: AppColors.softRose,
                        inactiveThumbColor: AppColors.textLight,
                        inactiveTrackColor: AppColors.creamAccent,
                        onChanged: (val) {
                          setState(() {
                            _isAvailable = val;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                // Calculate and show recency warning if applicable
                if (_hasDonatedBefore) ...[
                  () {
                    bool hasDonatedRecently = false;
                    int remainingDays = 0;
                    if (_lastDonationDate != null) {
                      final today = DateTime(
                        DateTime.now().year,
                        DateTime.now().month,
                        DateTime.now().day,
                      );
                      final donationDate = DateTime(
                        _lastDonationDate!.year,
                        _lastDonationDate!.month,
                        _lastDonationDate!.day,
                      );
                      final difference = today.difference(donationDate).inDays;
                      if (difference < 90) {
                        hasDonatedRecently = true;
                        remainingDays = 90 - difference;
                      }
                    }
                    if (_isAvailable && hasDonatedRecently) {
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
                      shadowColor: AppColors.deepBloodRed.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _isSaving ? null : _submitForm,
                    child: _isSaving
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
                color: isSelected ? AppColors.deepBloodRed : AppColors.textMedium,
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
                  color: isSelected ? AppColors.deepBloodRed : Colors.transparent,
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
