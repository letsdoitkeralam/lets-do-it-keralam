import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/donor_service.dart';
import '../../data/models/donor_model.dart';
import 'donor_registration_event.dart';
import 'donor_registration_state.dart';

class DonorRegistrationBloc
    extends Bloc<DonorRegistrationEvent, DonorRegistrationState> {
  final DonorService _donorService = DonorService();

  DonorRegistrationBloc() : super(DonorRegistrationState()) {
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

    on<SubmitDonorRegistration>((event, emit) async {
      if (state.selectedBloodGroup == null) {
        emit(state.copyWith(errorMessage: () => "Please select your blood group."));
        return;
      }

      final age = int.tryParse(event.age.trim());
      if (age == null || age < 18 || age > 75) {
        emit(state.copyWith(errorMessage: () => "Age must be between 18 and 75 to donate"));
        return;
      }

      if (state.selectedState == null ||
          state.selectedDistrict == null ||
          state.selectedConstituency == null ||
          state.selectedPanchayat == null) {
        emit(state.copyWith(errorMessage: () => "All location fields are required."));
        return;
      }

      emit(state.copyWith(isSaving: true, errorMessage: () => null));

      try {
        final uid = FirebaseAuth.instance.currentUser?.uid ??
            Random().nextInt(9999).toString();

        final newDonor = DonorModel(
          donorId: uid,
          donorDisplayId: DonorModel.generateDisplayId(uid),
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

        await _donorService.saveDonorProfile(newDonor);
        emit(state.copyWith(isSaving: false, registeredDonor: () => newDonor));
      } catch (e) {
        emit(state.copyWith(isSaving: false, errorMessage: () => e.toString()));
      }
    });

    on<ClearDonorRegistrationError>((event, emit) {
      emit(state.copyWith(errorMessage: () => null));
    });
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Never or N/A";
    return "${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}";
  }
}
