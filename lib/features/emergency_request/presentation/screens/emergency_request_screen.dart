// ignore_for_file: deprecated_member_use

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/location_service.dart';
import '../../data/models/emergency_request_model.dart';
import '../../data/services/emergency_request_service.dart';
import '../../../../core/utils/app_talker.dart';

class EmergencyRequestScreen extends StatefulWidget {
  const EmergencyRequestScreen({super.key});

  @override
  State<EmergencyRequestScreen> createState() => _EmergencyRequestScreenState();
}

class _EmergencyRequestScreenState extends State<EmergencyRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final EmergencyRequestService _requestService = EmergencyRequestService();
  
  String? _selectedState;
  String? _selectedDistrict;
  String? _selectedConstituency;
  String? _selectedPanchayat;
  String? _selectedBloodGroup;
  int? _unitsNeeded;
  bool _isSaving = false;

  final List<String> _bloodGroups = ['A+', 'A-', 'B+', 'B-', 'O+', 'O-', 'AB+', 'AB-'];

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Error: You must be logged in to request blood."),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedState == null ||
        _selectedDistrict == null ||
        _selectedConstituency == null ||
        _selectedPanchayat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select a complete location (State, District, Constituency, Panchayat)."),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (_selectedBloodGroup == null || _unitsNeeded == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please select both blood group and required units."),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final docId = FirebaseFirestore.instance.collection('emergency_requests').doc().id;
      final request = EmergencyRequestModel(
        id: docId,
        userId: uid,
        state: _selectedState!,
        district: _selectedDistrict!,
        place: _selectedConstituency!,
        panchayat: _selectedPanchayat!,
        bloodGroup: _selectedBloodGroup!,
        units: _unitsNeeded!,
        createdAt: DateTime.now(),
        resolved: false,
      );

      await _requestService.createRequest(request);

      if (!mounted) return;
      
      // Return details to the calling screen
      Navigator.of(context).pop(request.toMap());

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Emergency request successfully broadcasted!"),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      );
    } catch (e, stackTrace) {
      AppTalker.error("Create Emergency Request", e, stackTrace);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString()),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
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
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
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
                    border: Border.all(color: AppColors.softRose, width: 1.2),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.campaign_rounded, color: AppColors.deepBloodRed, size: 32),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              "Broadcast Alert",
                              style: AppTextStyles.cardTitleUnselected.copyWith(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppColors.darkCrimson,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "Your request will be sent to all nearby verified donors matching your blood group.",
                              style: AppTextStyles.cardBodyUnselected.copyWith(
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
                  value: _selectedState,
                  dropdownColor: Colors.white,
                  decoration: _buildInputDecoration(
                    "Select State",
                    Icons.map_outlined,
                  ),
                  items: LocationService.locations.keys.map((state) {
                    return DropdownMenuItem<String>(
                      value: state,
                      child: Text(state, style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 13, color: AppColors.textDark)),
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
                const SizedBox(height: 16),

                // District Dropdown wrapped with click feedback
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
                      dropdownColor: Colors.white,
                      decoration: _buildInputDecoration(
                        _selectedState == null ? "Select State first" : "Select District",
                        Icons.location_city_outlined,
                      ),
                      items: _selectedState == null
                          ? null
                          : LocationService.locations[_selectedState]!.keys.map((district) {
                              return DropdownMenuItem<String>(
                                value: district,
                                child: Text(district, style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 13, color: AppColors.textDark)),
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
                const SizedBox(height: 16),

                // Constituency Dropdown wrapped with click feedback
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
                      dropdownColor: Colors.white,
                      decoration: _buildInputDecoration(
                        _selectedDistrict == null ? "Select District first" : "Select Constituency / City",
                        Icons.location_on_outlined,
                      ),
                      items: _selectedDistrict == null
                          ? null
                          : LocationService.locations[_selectedState]![_selectedDistrict]!.keys.map((constituency) {
                              return DropdownMenuItem<String>(
                                value: constituency,
                                child: Text(constituency, style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 13, color: AppColors.textDark)),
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
                const SizedBox(height: 16),

                // Panchayat Dropdown wrapped with click feedback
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
                      dropdownColor: Colors.white,
                      decoration: _buildInputDecoration(
                        _selectedConstituency == null ? "Select Constituency first" : "Select Panchayat",
                        Icons.pin_drop_outlined,
                      ),
                      items: _selectedConstituency == null
                          ? null
                          : LocationService.locations[_selectedState]![_selectedDistrict]![_selectedConstituency]!.map((panchayat) {
                              return DropdownMenuItem<String>(
                                value: panchayat,
                                child: Text(panchayat, style: AppTextStyles.cardBodyUnselected.copyWith(fontSize: 13, color: AppColors.textDark)),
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
                  value: _selectedBloodGroup,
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
                    setState(() {
                      _selectedBloodGroup = val;
                    });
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
                  value: _unitsNeeded,
                  dropdownColor: Colors.white,
                  decoration: _buildInputDecoration(
                    "Units Required",
                    Icons.inventory_rounded,
                  ),
                  items: List.generate(10, (index) => index + 1).map((unit) {
                    return DropdownMenuItem(
                      value: unit,
                      child: Text(
                        "$unit Unit${unit > 1 ? 's' : ''}",
                        style: AppTextStyles.cardTitleUnselected.copyWith(fontSize: 13),
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _unitsNeeded = val;
                    });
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
                              strokeWidth: 2.5,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : Text(
                            "BROADCAST EMERGENCY REQUEST",
                            style: AppTextStyles.primaryButtonText.copyWith(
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
  }

  InputDecoration _buildInputDecoration(String hint, IconData prefixIcon) {
    return InputDecoration(
      hintText: hint,
      hintStyle: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textLight, fontSize: 13),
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
}
