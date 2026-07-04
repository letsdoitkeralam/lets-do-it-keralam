// ignore_for_file: deprecated_member_use

import 'package:blood_group/features/home/presentation/widgets/recent_donation_warning_banner.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/location_service.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import '../../../donor_registration/presentation/widgets/text_field_label.dart';
import '../../../donor_registration/presentation/widgets/blood_group_grid.dart';

class ProfileEditScreen extends StatefulWidget {
  final DonorModel donor;

  const ProfileEditScreen({super.key, required this.donor});

  @override
  State<ProfileEditScreen> createState() => _ProfileEditScreenState();
}

class _ProfileEditScreenState extends State<ProfileEditScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _ageController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;

  String? _selectedBloodGroup;
  String? _selectedState;
  String? _selectedDistrict;
  String? _selectedConstituency;
  String? _selectedPanchayat;
  DateTime? _lastDonationDate;
  late bool _isAvailable;
  bool _hasDonatedBefore = false;



  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.donor.name);
    _ageController = TextEditingController(text: widget.donor.age.toString());
    _phoneController = TextEditingController(text: widget.donor.phone);
    _emailController = TextEditingController(
      text: widget.donor.email == "Not provided" ? "" : widget.donor.email,
    );

    _selectedBloodGroup = widget.donor.bloodGroup;
    _lastDonationDate = _parseDate(widget.donor.lastDonationDate);
    _hasDonatedBefore = _lastDonationDate != null;
    _isAvailable = widget.donor.isAvailable;

    // Parse location (e.g., "Panchayat, Constituency, District, State" or legacy formats)
    // Initialize from explicit fields if available; otherwise parse location string robustly
    if (widget.donor.panchayat.isNotEmpty ||
        widget.donor.constituency.isNotEmpty ||
        widget.donor.district.isNotEmpty ||
        widget.donor.state.isNotEmpty) {
      _selectedPanchayat = widget.donor.panchayat.isEmpty ? null : widget.donor.panchayat;
      _selectedConstituency = widget.donor.constituency.isEmpty ? null : widget.donor.constituency;
      _selectedDistrict = widget.donor.district.isEmpty ? null : widget.donor.district;
      _selectedState = widget.donor.state.isEmpty ? null : widget.donor.state;
    } else {
      final parts = widget.donor.location.split(',').map((e) => e.trim()).toList();
      if (parts.length == 4) {
        _selectedPanchayat = parts[0];
        _selectedConstituency = parts[1];
        _selectedDistrict = parts[2];
        _selectedState = parts[3];
      } else if (parts.length == 3) {
        _selectedConstituency = parts[0];
        _selectedDistrict = parts[1];
        _selectedState = parts[2];
      } else if (parts.length == 2) {
        _selectedConstituency = parts[0];
        _selectedState = parts[1];

        // Find district and constituency if possible
        if (LocationService.locations.containsKey(_selectedState)) {
          final stateDistricts = LocationService.locations[_selectedState]!;
          outerLoop:
          for (final districtEntry in stateDistricts.entries) {
            for (final constituencyEntry in districtEntry.value.entries) {
              if (constituencyEntry.key == _selectedConstituency ||
                  constituencyEntry.value.contains(_selectedConstituency)) {
                _selectedDistrict = districtEntry.key;
                break outerLoop;
              }
            }
          }
        }
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  DateTime? _parseDate(String dateStr) {
    if (dateStr == "Never or N/A" || dateStr.isEmpty) return null;
    try {
      final parts = dateStr.split('/');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = int.parse(parts[1]);
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Never or N/A";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _lastDonationDate ?? DateTime.now(),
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
    if (picked != null && picked != _lastDonationDate) {
      setState(() {
        _lastDonationDate = picked;
      });
    }
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      if (_selectedBloodGroup == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Please select your blood group.",
              style: AppTextStyles.cardBodySelected.copyWith(
                color: AppColors.creamBackground,
              ),
            ),
            backgroundColor: AppColors.deepBloodRed,
          ),
        );
        return;
      }

      final updatedDonor = widget.donor.copyWith(
        name: _nameController.text.trim(),
        bloodGroup: _selectedBloodGroup!,
        age: int.parse(_ageController.text.trim()),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim().isEmpty
            ? "Not provided"
            : _emailController.text.trim(),
        location: "$_selectedPanchayat, $_selectedConstituency, $_selectedDistrict, $_selectedState",
        lastDonationDate: _hasDonatedBefore ? _formatDate(_lastDonationDate) : "Never or N/A",
        isAvailable: _isAvailable,
        panchayat: _selectedPanchayat ?? '',
        constituency: _selectedConstituency ?? '',
        district: _selectedDistrict ?? '',
        state: _selectedState ?? '',
      );

      Navigator.of(context).pop(updatedDonor);
    }
  }

  InputDecoration _buildInputDecoration(String hint, IconData prefixIcon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.cardBodyUnselected.copyWith(
        color: AppColors.textLight,
        fontSize: 14,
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
          "Edit Profile",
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
                // Section Title
                Text(
                  "Update Account Details",
                  style: AppTextStyles.screenTitle.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 6),
                Text(
                  "Make sure your contact information is up to date so people can reach you during critical needs.",
                  style: AppTextStyles.screenSubtitle,
                ),
                const SizedBox(height: 28),

                // Name Field
                const TextFieldLabel(text: "Full Name"),
                TextFormField(
                  controller: _nameController,
                  keyboardType: TextInputType.name,
                  style: AppTextStyles.screenSubtitle.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    "Enter your full name",
                    Icons.person_outline_rounded,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Full name is required";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Phone Field
                const TextFieldLabel(text: "Phone Number"),
                TextFormField(
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  style: AppTextStyles.screenSubtitle.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    "e.g. +91 9876543210",
                    Icons.phone_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Phone number is required";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Age Field
                const TextFieldLabel(text: "Age"),
                TextFormField(
                  controller: _ageController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: AppTextStyles.screenSubtitle.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: _buildInputDecoration(
                    "Enter your age",
                    Icons.cake_outlined,
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return "Age is required";
                    }
                    final age = int.tryParse(value.trim());
                    if (age == null || age < 18 || age > 65) {
                      return "Age must be between 18 and 65 to donate";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Email Field
                const TextFieldLabel(text: "Email Address (Optional)"),
                TextFormField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  style: AppTextStyles.screenSubtitle.copyWith(
                    color: AppColors.textDark,
                    fontWeight: FontWeight.w600,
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

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepBloodRed,
                      foregroundColor: AppColors.creamBackground,
                      elevation: 4,
                      shadowColor: AppColors.deepBloodRed.withOpacity(0.4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: _saveChanges,
                    child: Text(
                      "SAVE CHANGES",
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
