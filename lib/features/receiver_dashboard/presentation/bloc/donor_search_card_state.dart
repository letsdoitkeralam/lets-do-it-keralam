class DonorSearchCardState {
  final String? selectedState;
  final String? selectedDistrict;
  final String? selectedConstituency;
  final String? selectedPanchayat;
  final String? selectedBloodGroup;

  DonorSearchCardState({
    this.selectedState,
    this.selectedDistrict,
    this.selectedConstituency,
    this.selectedPanchayat,
    this.selectedBloodGroup,
  });

  bool get hasActiveFilters =>
      selectedState != null ||
      selectedDistrict != null ||
      selectedConstituency != null ||
      selectedPanchayat != null ||
      selectedBloodGroup != null;

  DonorSearchCardState copyWith({
    String? Function()? selectedState,
    String? Function()? selectedDistrict,
    String? Function()? selectedConstituency,
    String? Function()? selectedPanchayat,
    String? Function()? selectedBloodGroup,
  }) {
    return DonorSearchCardState(
      selectedState: selectedState != null ? selectedState() : this.selectedState,
      selectedDistrict: selectedDistrict != null ? selectedDistrict() : this.selectedDistrict,
      selectedConstituency: selectedConstituency != null ? selectedConstituency() : this.selectedConstituency,
      selectedPanchayat: selectedPanchayat != null ? selectedPanchayat() : this.selectedPanchayat,
      selectedBloodGroup: selectedBloodGroup != null ? selectedBloodGroup() : this.selectedBloodGroup,
    );
  }
}
