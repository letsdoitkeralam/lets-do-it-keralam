import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/donor_service.dart';
import '../../../donor_registration/data/models/donor_model.dart';
import 'donor_search_event.dart';
import 'donor_search_state.dart';

class DonorSearchBloc extends Bloc<DonorSearchEvent, DonorSearchState> {
  final DonorService _donorService = DonorService();
  StreamSubscription<List<DonorModel>>? _donorsSubscription;

  DonorSearchBloc() : super(DonorSearchState()) {
    on<LoadDonors>((event, emit) {
      emit(state.copyWith(isLoading: true, errorMessage: () => null, visibleCount: 15));
      _donorsSubscription?.cancel();
      _donorsSubscription = _donorService.getDonorsStream().listen(
        (donors) {
          add(UpdateDonorsList(donors));
        },
        onError: (e) {
          add(DonorsLoadErrorOccurred(e.toString()));
        },
      );
    });

    on<UpdateDonorsList>((event, emit) {
      final filtered = _applyFilters(
        event.donors,
        state.selectedState,
        state.selectedDistrict,
        state.selectedConstituency,
        state.selectedPanchayat,
        state.bloodGroupFilter,
      );
      emit(state.copyWith(
        isLoading: false,
        allDonors: event.donors,
        filteredDonors: filtered,
        errorMessage: () => null,
      ));
    });

    on<DonorsLoadErrorOccurred>((event, emit) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: () => event.error,
      ));
    });

    on<ChangeLocationFilters>((event, emit) {
      final filtered = _applyFilters(
        state.allDonors,
        event.state,
        event.district,
        event.constituency,
        event.panchayat,
        state.bloodGroupFilter,
      );
      emit(state.copyWith(
        selectedState: () => event.state,
        selectedDistrict: () => event.district,
        selectedConstituency: () => event.constituency,
        selectedPanchayat: () => event.panchayat,
        filteredDonors: filtered,
        visibleCount: 15,
      ));
    });

    on<ChangeBloodGroupFilter>((event, emit) {
      final filtered = _applyFilters(
        state.allDonors,
        state.selectedState,
        state.selectedDistrict,
        state.selectedConstituency,
        state.selectedPanchayat,
        event.bloodGroup,
      );
      emit(state.copyWith(
        bloodGroupFilter: () => event.bloodGroup,
        filteredDonors: filtered,
        visibleCount: 15,
      ));
    });

    on<LoadMoreSearchDonors>((event, emit) {
      emit(state.copyWith(visibleCount: state.visibleCount + 20));
    });
  }

  List<DonorModel> _applyFilters(
    List<DonorModel> donors,
    String? sState,
    String? sDistrict,
    String? sConstituency,
    String? sPanchayat,
    String? bloodGroup,
  ) {
    final currentUserId = FirebaseAuth.instance.currentUser?.uid;
    return donors.where((donor) {
      if (donor.donorId == currentUserId) return false;

      String donorPanchayat = donor.panchayat;
      String donorConstituency = donor.constituency;
      String donorDistrict = donor.district;
      String donorState = donor.state;

      if (donorPanchayat.isEmpty &&
          donorConstituency.isEmpty &&
          donorDistrict.isEmpty &&
          donorState.isEmpty) {
        final parts = donor.location.split(',').map((e) => e.trim()).toList();
        if (parts.length == 4) {
          donorPanchayat = parts[0];
          donorConstituency = parts[1];
          donorDistrict = parts[2];
          donorState = parts[3];
        } else if (parts.length == 3) {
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

      final matchesState = sState == null ||
          donorState.toLowerCase() == sState.toLowerCase();

      final matchesDistrict = sDistrict == null ||
          donorDistrict.toLowerCase() == sDistrict.toLowerCase();

      final matchesConstituency = sConstituency == null ||
          donorConstituency.toLowerCase() == sConstituency.toLowerCase();

      final matchesPanchayat = sPanchayat == null ||
          donorPanchayat.toLowerCase() == sPanchayat.toLowerCase();

      final matchesBloodGroup =
          bloodGroup == null || donor.bloodGroup == bloodGroup;

      return matchesState &&
          matchesDistrict &&
          matchesConstituency &&
          matchesPanchayat &&
          matchesBloodGroup;
    }).toList();
  }

  @override
  Future<void> close() {
    _donorsSubscription?.cancel();
    return super.close();
  }
}
