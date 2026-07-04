import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/models/emergency_request_model.dart';
import '../../data/services/emergency_request_service.dart';
import 'emergency_request_event.dart';
import 'emergency_request_state.dart';

class EmergencyRequestBloc
    extends Bloc<EmergencyRequestEvent, EmergencyRequestState> {
  final EmergencyRequestService _requestService = EmergencyRequestService();

  EmergencyRequestBloc() : super(EmergencyRequestState()) {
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

    on<ChangeBloodGroup>((event, emit) {
      emit(state.copyWith(selectedBloodGroup: () => event.bloodGroup));
    });

    on<ChangeUnits>((event, emit) {
      emit(state.copyWith(unitsNeeded: () => event.units));
    });

    on<SubmitEmergencyRequest>((event, emit) async {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        emit(state.copyWith(
            errorMessage: () => "You must be logged in to request blood."));
        return;
      }

      if (state.selectedState == null ||
          state.selectedDistrict == null ||
          state.selectedConstituency == null ||
          state.selectedPanchayat == null) {
        emit(state.copyWith(
            errorMessage: () =>
                "Please select a complete location (State, District, Constituency, Panchayat)."));
        return;
      }

      if (state.selectedBloodGroup == null || state.unitsNeeded == null) {
        emit(state.copyWith(
            errorMessage: () =>
                "Please select both blood group and required units."));
        return;
      }

      emit(state.copyWith(isSaving: true, errorMessage: () => null));

      try {
        final docId = FirebaseFirestore.instance
            .collection('emergency_requests')
            .doc()
            .id;
        final request = EmergencyRequestModel(
          id: docId,
          userId: uid,
          state: state.selectedState!,
          district: state.selectedDistrict!,
          place: state.selectedConstituency!,
          panchayat: state.selectedPanchayat!,
          bloodGroup: state.selectedBloodGroup!,
          units: state.unitsNeeded!,
          createdAt: DateTime.now(),
          resolved: false,
        );

        await _requestService.createRequest(request);
        emit(state.copyWith(
            isSaving: false, successRequest: () => request));
      } catch (e) {
        emit(state.copyWith(
            isSaving: false, errorMessage: () => e.toString()));
      }
    });

    on<ClearEmergencyRequestError>((event, emit) {
      emit(state.copyWith(errorMessage: () => null));
    });
  }
}
