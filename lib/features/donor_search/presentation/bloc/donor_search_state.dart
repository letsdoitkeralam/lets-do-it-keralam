import '../../../donor_registration/data/models/donor_model.dart';

class DonorSearchState {
  final List<DonorModel> allDonors;
  final List<DonorModel> filteredDonors;
  final bool isLoading;
  final String? errorMessage;
  final String? selectedState;
  final String? selectedDistrict;
  final String? selectedConstituency;
  final String? selectedPanchayat;
  final String? bloodGroupFilter;
  final int visibleCount;

  DonorSearchState({
    this.allDonors = const [],
    this.filteredDonors = const [],
    this.isLoading = true,
    this.errorMessage,
    this.selectedState,
    this.selectedDistrict,
    this.selectedConstituency,
    this.selectedPanchayat,
    this.bloodGroupFilter,
    this.visibleCount = 15,
  });

  DonorSearchState copyWith({
    List<DonorModel>? allDonors,
    List<DonorModel>? filteredDonors,
    bool? isLoading,
    String? Function()? errorMessage,
    String? Function()? selectedState,
    String? Function()? selectedDistrict,
    String? Function()? selectedConstituency,
    String? Function()? selectedPanchayat,
    String? Function()? bloodGroupFilter,
    int? visibleCount,
  }) {
    return DonorSearchState(
      allDonors: allDonors ?? this.allDonors,
      filteredDonors: filteredDonors ?? this.filteredDonors,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      selectedState: selectedState != null ? selectedState() : this.selectedState,
      selectedDistrict: selectedDistrict != null ? selectedDistrict() : this.selectedDistrict,
      selectedConstituency: selectedConstituency != null ? selectedConstituency() : this.selectedConstituency,
      selectedPanchayat: selectedPanchayat != null ? selectedPanchayat() : this.selectedPanchayat,
      bloodGroupFilter: bloodGroupFilter != null ? bloodGroupFilter() : this.bloodGroupFilter,
      visibleCount: visibleCount ?? this.visibleCount,
    );
  }
}
