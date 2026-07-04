import '../../../donor_registration/data/models/donor_model.dart';

class ProfileEditState {
  final String? selectedBloodGroup;
  final String? selectedState;
  final String? selectedDistrict;
  final String? selectedConstituency;
  final String? selectedPanchayat;
  final DateTime? lastDonationDate;
  final bool isAvailable;
  final bool hasDonatedBefore;
  final bool isSaving;
  final DonorModel? updatedDonor;
  final String? errorMessage;

  ProfileEditState({
    this.selectedBloodGroup,
    this.selectedState,
    this.selectedDistrict,
    this.selectedConstituency,
    this.selectedPanchayat,
    this.lastDonationDate,
    this.isAvailable = false,
    this.hasDonatedBefore = false,
    this.isSaving = false,
    this.updatedDonor,
    this.errorMessage,
  });

  ProfileEditState copyWith({
    String? Function()? selectedBloodGroup,
    String? Function()? selectedState,
    String? Function()? selectedDistrict,
    String? Function()? selectedConstituency,
    String? Function()? selectedPanchayat,
    DateTime? Function()? lastDonationDate,
    bool? isAvailable,
    bool? hasDonatedBefore,
    bool? isSaving,
    DonorModel? Function()? updatedDonor,
    String? Function()? errorMessage,
  }) {
    return ProfileEditState(
      selectedBloodGroup: selectedBloodGroup != null ? selectedBloodGroup() : this.selectedBloodGroup,
      selectedState: selectedState != null ? selectedState() : this.selectedState,
      selectedDistrict: selectedDistrict != null ? selectedDistrict() : this.selectedDistrict,
      selectedConstituency: selectedConstituency != null ? selectedConstituency() : this.selectedConstituency,
      selectedPanchayat: selectedPanchayat != null ? selectedPanchayat() : this.selectedPanchayat,
      lastDonationDate: lastDonationDate != null ? lastDonationDate() : this.lastDonationDate,
      isAvailable: isAvailable ?? this.isAvailable,
      hasDonatedBefore: hasDonatedBefore ?? this.hasDonatedBefore,
      isSaving: isSaving ?? this.isSaving,
      updatedDonor: updatedDonor != null ? updatedDonor() : this.updatedDonor,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
