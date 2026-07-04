import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:blood_group/features/admin/data/services/admin_service.dart';
import 'package:blood_group/core/services/location_service.dart';
import 'location_event.dart';
import 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final AdminService _adminService = AdminService.instance;

  LocationBloc() : super(LocationState()) {
    on<FetchLocations>((event, emit) async {
      emit(state.copyWith(isLoading: true));
      await LocationService.init();
      emit(state.copyWith(isLoading: false));
    });

    add(FetchLocations());

    on<ChangeStateSelection>((event, emit) {
      emit(state.copyWith(
        selectedState: () => event.state,
        selectedDistrict: () => null,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<ChangeDistrictSelection>((event, emit) {
      if (state.selectedState == null || state.selectedState!.isEmpty) {
        debugPrint("LocationBloc: ChangeDistrictSelection failed. State is empty/null.");
        emit(state.copyWith(
          errorMessage: () => "Please select State first",
        ));
        return;
      }
      emit(state.copyWith(
        selectedDistrict: () => event.district,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
        errorMessage: () => null,
      ));
    });

    on<ChangeConstituencySelection>((event, emit) {
      if (state.selectedDistrict == null || state.selectedDistrict!.isEmpty) {
        debugPrint("LocationBloc: ChangeConstituencySelection failed. District is empty/null.");
        emit(state.copyWith(
          errorMessage: () => "Please select District first",
        ));
        return;
      }
      emit(state.copyWith(
        selectedConstituency: () => event.constituency,
        selectedPanchayat: () => null,
        errorMessage: () => null,
      ));
    });

    on<ChangePanchayatSelection>((event, emit) {
      if (state.selectedConstituency == null || state.selectedConstituency!.isEmpty) {
        debugPrint("LocationBloc: ChangePanchayatSelection failed. Constituency is empty/null.");
        emit(state.copyWith(
          errorMessage: () => "Please select Constituency first",
        ));
        return;
      }
      emit(state.copyWith(
        selectedPanchayat: () => event.panchayat,
        errorMessage: () => null,
      ));
    });

    on<ToggleCustomState>((event, emit) {
      emit(state.copyWith(
        isCustomState: !state.isCustomState,
        selectedState: () => null,
        selectedDistrict: () => null,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<ToggleCustomDistrict>((event, emit) {
      emit(state.copyWith(
        isCustomDistrict: !state.isCustomDistrict,
        selectedDistrict: () => null,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<ToggleCustomConstituency>((event, emit) {
      emit(state.copyWith(
        isCustomConstituency: !state.isCustomConstituency,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<ToggleCustomPanchayat>((event, emit) {
      emit(state.copyWith(
        isCustomPanchayat: !state.isCustomPanchayat,
        selectedPanchayat: () => null,
      ));
    });

    on<SaveLocationEntry>((event, emit) async {
      emit(state.copyWith(isSaving: true, errorMessage: () => null, successMessage: () => null));
      try {
        await _adminService.addCustomLocation(
          state: event.state,
          district: event.district,
          constituency: event.constituency,
          panchayat: event.panchayat,
        );
        await LocationService.init();
        emit(state.copyWith(
          isSaving: false,
          successMessage: () => "Location entry added successfully!",
          selectedPanchayat: () => null,
        ));
      } catch (e) {
        emit(state.copyWith(
          isSaving: false,
          errorMessage: () => "Failed to save location: $e",
        ));
      }
    });

    on<DeleteLocationHierarchyEvent>((event, emit) async {
      emit(state.copyWith(isDeleting: true, errorMessage: () => null, successMessage: () => null));
      try {
        await _adminService.deleteLocation(
          state: event.state,
          district: event.district,
          constituency: event.constituency,
          panchayat: event.panchayat,
        );
        await LocationService.init();

        // If the deleted element was currently selected, reset it
        String? newSelectedState = state.selectedState;
        String? newSelectedDistrict = state.selectedDistrict;
        String? newSelectedConstituency = state.selectedConstituency;
        String? newSelectedPanchayat = state.selectedPanchayat;

        if (event.state == state.selectedState) {
          if (event.district == null) {
            newSelectedState = null;
            newSelectedDistrict = null;
            newSelectedConstituency = null;
            newSelectedPanchayat = null;
          } else if (event.district == state.selectedDistrict) {
            if (event.constituency == null) {
              newSelectedDistrict = null;
              newSelectedConstituency = null;
              newSelectedPanchayat = null;
            } else if (event.constituency == state.selectedConstituency) {
              if (event.panchayat == null) {
                newSelectedConstituency = null;
                newSelectedPanchayat = null;
              } else if (event.panchayat == state.selectedPanchayat) {
                newSelectedPanchayat = null;
              }
            }
          }
        }

        emit(state.copyWith(
          isDeleting: false,
          successMessage: () => "Location deleted successfully!",
          selectedState: () => newSelectedState,
          selectedDistrict: () => newSelectedDistrict,
          selectedConstituency: () => newSelectedConstituency,
          selectedPanchayat: () => newSelectedPanchayat,
        ));
      } catch (e) {
        emit(state.copyWith(
          isDeleting: false,
          errorMessage: () => "Failed to delete location: $e",
        ));
      }
    });

    on<ClearStatusMessages>((event, emit) {
      emit(state.copyWith(
        errorMessage: () => null,
        successMessage: () => null,
      ));
    });

    on<UpdateSearchQuery>((event, emit) {
      emit(state.copyWith(searchQuery: event.query));
    });

    on<ResetCustomToggles>((event, emit) {
      emit(state.copyWith(
        isCustomState: false,
        isCustomDistrict: false,
        isCustomConstituency: false,
        isCustomPanchayat: true,
        selectedState: () => null,
        selectedDistrict: () => null,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
        errorMessage: () => null,
        successMessage: () => null,
      ));
    });
  }
}
