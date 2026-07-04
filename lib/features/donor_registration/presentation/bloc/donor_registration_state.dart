import '../../data/models/donor_model.dart';

class DonorRegistrationState {
  final String? selectedBloodGroup;
  final String? selectedState;
  final String? selectedDistrict;
  final String? selectedConstituency;
  final String? selectedPanchayat;
  final DateTime? lastDonationDate;
  final bool isAvailable;
  final bool hasDonatedBefore;
  final bool isSaving;
  final DonorModel? registeredDonor;
  final String? errorMessage;

  DonorRegistrationState({
    this.selectedBloodGroup,
    this.selectedState,
    this.selectedDistrict,
    this.selectedConstituency,
    this.selectedPanchayat,
    this.lastDonationDate,
    this.isAvailable = true,
    this.hasDonatedBefore = false,
    this.isSaving = false,
    this.registeredDonor,
    this.errorMessage,
  });

  DonorRegistrationState copyWith({
    String? Function()? selectedBloodGroup,
    String? Function()? selectedState,
    String? Function()? selectedDistrict,
    String? Function()? selectedConstituency,
    String? Function()? selectedPanchayat,
    DateTime? Function()? lastDonationDate,
    bool? isAvailable,
    bool? hasDonatedBefore,
    bool? isSaving,
    DonorModel? Function()? registeredDonor,
    String? Function()? errorMessage,
  }) {
    return DonorRegistrationState(
      selectedBloodGroup: selectedBloodGroup != null ? selectedBloodGroup() : this.selectedBloodGroup,
      selectedState: selectedState != null ? selectedState() : this.selectedState,
      selectedDistrict: selectedDistrict != null ? selectedDistrict() : this.selectedDistrict,
      selectedConstituency: selectedConstituency != null ? selectedConstituency() : this.selectedConstituency,
      selectedPanchayat: selectedPanchayat != null ? selectedPanchayat() : this.selectedPanchayat,
      lastDonationDate: lastDonationDate != null ? lastDonationDate() : this.lastDonationDate,
      isAvailable: isAvailable ?? this.isAvailable,
      hasDonatedBefore: hasDonatedBefore ?? this.hasDonatedBefore,
      isSaving: isSaving ?? this.isSaving,
      registeredDonor: registeredDonor != null ? registeredDonor() : this.registeredDonor,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}
