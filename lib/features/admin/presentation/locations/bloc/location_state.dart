class LocationState {
  final String? selectedState;
  final String? selectedDistrict;
  final String? selectedConstituency;
  final String? selectedPanchayat;

  final bool isCustomState;
  final bool isCustomDistrict;
  final bool isCustomConstituency;
  final bool isCustomPanchayat;

  final bool isSaving;
  final bool isDeleting;
  final bool isLoading;

  final String? errorMessage;
  final String? successMessage;
  final String searchQuery;

  LocationState({
    this.selectedState,
    this.selectedDistrict,
    this.selectedConstituency,
    this.selectedPanchayat,
    this.isCustomState = false,
    this.isCustomDistrict = false,
    this.isCustomConstituency = false,
    this.isCustomPanchayat = true,
    this.isSaving = false,
    this.isDeleting = false,
    this.isLoading = false,
    this.errorMessage,
    this.successMessage,
    this.searchQuery = "",
  });

  LocationState copyWith({
    String? Function()? selectedState,
    String? Function()? selectedDistrict,
    String? Function()? selectedConstituency,
    String? Function()? selectedPanchayat,
    bool? isCustomState,
    bool? isCustomDistrict,
    bool? isCustomConstituency,
    bool? isCustomPanchayat,
    bool? isSaving,
    bool? isDeleting,
    bool? isLoading,
    String? Function()? errorMessage,
    String? Function()? successMessage,
    String? searchQuery,
  }) {
    return LocationState(
      selectedState: selectedState != null ? selectedState() : this.selectedState,
      selectedDistrict: selectedDistrict != null ? selectedDistrict() : this.selectedDistrict,
      selectedConstituency: selectedConstituency != null ? selectedConstituency() : this.selectedConstituency,
      selectedPanchayat: selectedPanchayat != null ? selectedPanchayat() : this.selectedPanchayat,
      isCustomState: isCustomState ?? this.isCustomState,
      isCustomDistrict: isCustomDistrict ?? this.isCustomDistrict,
      isCustomConstituency: isCustomConstituency ?? this.isCustomConstituency,
      isCustomPanchayat: isCustomPanchayat ?? this.isCustomPanchayat,
      isSaving: isSaving ?? this.isSaving,
      isDeleting: isDeleting ?? this.isDeleting,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      successMessage: successMessage != null ? successMessage() : this.successMessage,
      searchQuery: searchQuery ?? this.searchQuery,
    );
  }
}
