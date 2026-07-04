import '../../data/models/emergency_request_model.dart';

class EmergencyRequestState {
  final String? selectedState;
  final String? selectedDistrict;
  final String? selectedConstituency;
  final String? selectedPanchayat;
  final String? selectedBloodGroup;
  final int? unitsNeeded;
  final bool isSaving;
  final EmergencyRequestModel? successRequest;
  final String? errorMessage;

  EmergencyRequestState({
    this.selectedState,
    this.selectedDistrict,
    this.selectedConstituency,
    this.selectedPanchayat,
    this.selectedBloodGroup,
    this.unitsNeeded,
    this.isSaving = false,
    this.successRequest,
    this.errorMessage,
  });

  EmergencyRequestState copyWith({
    String? Function()? selectedState,
    String? Function()? selectedDistrict,
    String? Function()? selectedConstituency,
    String? Function()? selectedPanchayat,
    String? Function()? selectedBloodGroup,
    int? Function()? unitsNeeded,
    bool? isSaving,
    EmergencyRequestModel? Function()? successRequest,
    String? Function()? errorMessage,
  }) {
    return EmergencyRequestState(
      selectedState: selectedState != null ? selectedState() : this.selectedState,
      selectedDistrict: selectedDistrict != null ? selectedDistrict() : this.selectedDistrict,
      selectedConstituency: selectedConstituency != null ? selectedConstituency() : this.selectedConstituency,
      selectedPanchayat: selectedPanchayat != null ? selectedPanchayat() : this.selectedPanchayat,
      selectedBloodGroup: selectedBloodGroup != null ? selectedBloodGroup() : this.selectedBloodGroup,
      unitsNeeded: unitsNeeded != null ? unitsNeeded() : this.unitsNeeded,
      isSaving: isSaving ?? this.isSaving,
      successRequest: successRequest != null ? successRequest() : this.successRequest,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
