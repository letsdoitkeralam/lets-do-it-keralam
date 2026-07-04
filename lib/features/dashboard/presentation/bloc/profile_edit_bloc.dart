import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/services/location_service.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import 'profile_edit_event.dart';
import 'profile_edit_state.dart';

class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  ProfileEditBloc() : super(ProfileEditState()) {
    on<InitProfileEdit>((event, emit) {
      final donor = event.donor;
      final lastDonation = _parseDate(donor.lastDonationDate);
      final hasDonated = lastDonation != null;

      String? selectedPanchayat;
      String? selectedConstituency;
      String? selectedDistrict;
      String? selectedState;

      if (donor.panchayat.isNotEmpty ||
          donor.constituency.isNotEmpty ||
          donor.district.isNotEmpty ||
          donor.state.isNotEmpty) {
        selectedPanchayat = donor.panchayat.isEmpty ? null : donor.panchayat;
        selectedConstituency = donor.constituency.isEmpty ? null : donor.constituency;
        selectedDistrict = donor.district.isEmpty ? null : donor.district;
        selectedState = donor.state.isEmpty ? null : donor.state;
      } else {
        final parts = donor.location.split(',').map((e) => e.trim()).toList();
        if (parts.length == 4) {
          selectedPanchayat = parts[0];
          selectedConstituency = parts[1];
          selectedDistrict = parts[2];
          selectedState = parts[3];
        } else if (parts.length == 3) {
          selectedConstituency = parts[0];
          selectedDistrict = parts[1];
          selectedState = parts[2];
        } else if (parts.length == 2) {
          selectedConstituency = parts[0];
          selectedState = parts[1];

          if (LocationService.locations.containsKey(selectedState)) {
            final stateDistricts = LocationService.locations[selectedState]!;
            outerLoop:
            for (final districtEntry in stateDistricts.entries) {
              for (final constituencyEntry in districtEntry.value.entries) {
                if (constituencyEntry.key == selectedConstituency ||
                    constituencyEntry.value.contains(selectedConstituency)) {
                  selectedDistrict = districtEntry.key;
                  break outerLoop;
                }
              }
            }
          }
        }
      }

      emit(ProfileEditState(
        selectedBloodGroup: donor.bloodGroup,
        selectedState: selectedState,
        selectedDistrict: selectedDistrict,
        selectedConstituency: selectedConstituency,
        selectedPanchayat: selectedPanchayat,
        lastDonationDate: lastDonation,
        hasDonatedBefore: hasDonated,
        isAvailable: donor.isAvailable,
      ));
    });

    on<ChangeBloodGroup>((event, emit) {
      emit(state.copyWith(selectedBloodGroup: () => event.bloodGroup));
    });

    on<ChangeState>((event, emit) {
      emit(state.copyWith(
        selectedState: () => event.state,
        selectedDistrict: () => null,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<ChangeDistrict>((event, emit) {
      emit(state.copyWith(
        selectedDistrict: () => event.district,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<ChangeConstituency>((event, emit) {
      emit(state.copyWith(
        selectedConstituency: () => event.constituency,
        selectedPanchayat: () => null,
      ));
    });

    on<ChangePanchayat>((event, emit) {
      emit(state.copyWith(selectedPanchayat: () => event.panchayat));
    });

    on<ChangeDonationStatus>((event, emit) {
      emit(state.copyWith(
        hasDonatedBefore: event.hasDonated,
        lastDonationDate: () => event.hasDonated ? state.lastDonationDate : null,
      ));
    });

    on<ChangeLastDonationDate>((event, emit) {
      emit(state.copyWith(lastDonationDate: () => event.date));
    });

    on<ChangeAvailability>((event, emit) {
      emit(state.copyWith(isAvailable: event.isAvailable));
    });

    on<SubmitProfileEdit>((event, emit) {
      if (state.selectedBloodGroup == null) {
        emit(state.copyWith(errorMessage: () => "Please select your blood group."));
        return;
      }

      final age = int.tryParse(event.age.trim());
      if (age == null || age < 18 || age > 65) {
        emit(state.copyWith(errorMessage: () => "Age must be between 18 and 65 to donate"));
        return;
      }

      if (state.selectedState == null ||
          state.selectedDistrict == null ||
          state.selectedConstituency == null ||
          state.selectedPanchayat == null) {
        emit(state.copyWith(errorMessage: () => "All location fields are required."));
        return;
      }

      final updatedDonor = event.originalDonor.copyWith(
        name: event.name.trim(),
        bloodGroup: state.selectedBloodGroup!,
        age: age,
        phone: event.phone.trim(),
        email: event.email.trim().isEmpty ? "Not provided" : event.email.trim(),
        location: "${state.selectedPanchayat}, ${state.selectedConstituency}, ${state.selectedDistrict}, ${state.selectedState}",
        lastDonationDate: state.hasDonatedBefore ? _formatDate(state.lastDonationDate) : "Never or N/A",
        isAvailable: state.isAvailable,
        panchayat: state.selectedPanchayat ?? '',
        constituency: state.selectedConstituency ?? '',
        district: state.selectedDistrict ?? '',
        state: state.selectedState ?? '',
      );

      emit(state.copyWith(updatedDonor: () => updatedDonor));
    });

    on<ClearProfileEditError>((event, emit) {
      emit(state.copyWith(errorMessage: () => null));
    });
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
}
