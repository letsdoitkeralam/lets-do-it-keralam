import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import '../../../../core/services/donor_service.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import '../../../receiver_dashboard/presentation/widgets/donor_list_item.dart';
import '../../../receiver_dashboard/presentation/widgets/donor_search_card.dart';

class DonorSearchScreen extends StatefulWidget {
  const DonorSearchScreen({super.key});

  @override
  State<DonorSearchScreen> createState() => _DonorSearchScreenState();
}

class _DonorSearchScreenState extends State<DonorSearchScreen> {
  final DonorService _donorService = DonorService();

  List<DonorModel> _allDonors = [];
  List<DonorModel> _filteredDonors = [];
  bool _isLoadingDonors = true;
  String? _donorLoadError;

  String? _selectedState;
  String? _selectedDistrict;
  String? _selectedConstituency;
  String? _selectedPanchayat;
  String? _bloodGroupFilter;

  @override
  void initState() {
    super.initState();

    // Subscribe to Firestore donors stream
    _donorService.getDonorsStream().listen(
      (donors) {
        if (!mounted) return;
        final uid = FirebaseAuth.instance.currentUser?.uid;
        debugPrint(
          "[DonorSearchScreen] Stream loaded ${donors.length} total donors. Current user UID: $uid",
        );
        for (var d in donors) {
          debugPrint(" - Donor in DB: name=${d.name}, id=${d.donorId}");
        }
        setState(() {
          _allDonors = donors;
          _isLoadingDonors = false;
          _donorLoadError = null;
          _applyFilters();
        });
      },
      onError: (e) {
        if (!mounted) return;
        debugPrint("[DonorSearchScreen] Stream error: $e");
        setState(() {
          _isLoadingDonors = false;
          _donorLoadError = 'Failed to load donors: $e';
        });
      },
    );
  }

  void _applyFilters() {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    _filteredDonors = _allDonors.where((donor) {
      if (donor.donorId == currentUserId) return false;

      // Use explicit fields if available; otherwise parse location string robustly
      String donorPanchayat = donor.panchayat;
      String donorConstituency = donor.constituency;
      String donorDistrict = donor.district;
      String donorState = donor.state;

      if (donorPanchayat.isEmpty && donorConstituency.isEmpty && donorDistrict.isEmpty && donorState.isEmpty) {
        final parts = donor.location.split(',').map((e) => e.trim()).toList();
        if (parts.length == 4) {
          donorPanchayat = parts[0];
          donorConstituency = parts[1];
          donorDistrict = parts[2];
          donorState = parts[3];
        } else if (parts.length == 3) {
          // legacy format: "Place, District, State" -> treat Place as Constituency
          donorConstituency = parts[0];
          donorDistrict = parts[1];
          donorState = parts[2];
        } else if (parts.length == 2) {
          donorConstituency = parts[0];
          donorState = parts[1];
        } else if (parts.length == 1) {
          donorConstituency = parts[0];
        }
      }

      // Match State
      final matchesState =
          _selectedState == null ||
          donorState.toLowerCase() == _selectedState!.toLowerCase();

      // Match District
      final matchesDistrict =
          _selectedDistrict == null ||
          donorDistrict.toLowerCase() == _selectedDistrict!.toLowerCase();

      // Match Constituency/City
      final matchesConstituency =
          _selectedConstituency == null ||
          donorConstituency.toLowerCase() == _selectedConstituency!.toLowerCase();

      // Match Panchayat
      final matchesPanchayat =
          _selectedPanchayat == null ||
          donorPanchayat.toLowerCase() == _selectedPanchayat!.toLowerCase();

      // Blood Group filter
      final matchesBloodGroup =
          _bloodGroupFilter == null || donor.bloodGroup == _bloodGroupFilter;

      return matchesState &&
          matchesDistrict &&
          matchesConstituency &&
          matchesPanchayat &&
          matchesBloodGroup;
    }).toList();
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
          "Search Donors",
          style: AppTextStyles.screenTitle.copyWith(fontSize: 22),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Donor Search Card
              DonorSearchCard(
                onLocationChanged: (state, district, constituency, panchayat) {
                  setState(() {
                    _selectedState = state;
                    _selectedDistrict = district;
                    _selectedConstituency = constituency;
                    _selectedPanchayat = panchayat;
                    _applyFilters();
                  });
                },
                onBloodGroupFilterChanged: (val) {
                  setState(() {
                    _bloodGroupFilter = val;
                    _applyFilters();
                  });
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
                  // Text(
                  //   "${_filteredDonors.length} Found",
                  //   style: AppTextStyles.cardBodyUnselected.copyWith(
                  //     fontSize: 12,
                  //     color: AppColors.textLight,
                  //     fontWeight: FontWeight.bold,
                  //   ),
                  // ),
                ],
              ),
              const SizedBox(height: 12),

              // Donors List
              _isLoadingDonors
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.symmetric(vertical: 32),
                        child: CircularProgressIndicator(
                          color: AppColors.deepBloodRed,
                        ),
                      ),
                    )
                  : _donorLoadError != null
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
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              fontSize: 14,
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _donorLoadError!,
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              fontSize: 12,
                              color: AppColors.textLight,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : _filteredDonors.isEmpty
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
                            _allDonors.isEmpty
                                ? "No donors registered yet"
                                : "No matching donors found",
                            style: AppTextStyles.cardTitleUnselected.copyWith(
                              fontSize: 14,
                              color: AppColors.textMedium,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _allDonors.isEmpty
                                ? "Donors will appear here once they register."
                                : "Try modifying your location dropdown filters or blood group chip.",
                            style: AppTextStyles.cardBodyUnselected.copyWith(
                              fontSize: 12,
                              color: AppColors.textLight,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _filteredDonors.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        return DonorListItem(donor: _filteredDonors[index]);
                      },
                    ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}
