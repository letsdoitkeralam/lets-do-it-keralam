import 'package:flutter_bloc/flutter_bloc.dart';
import 'donor_search_card_event.dart';
import 'donor_search_card_state.dart';

class DonorSearchCardBloc
    extends Bloc<DonorSearchCardEvent, DonorSearchCardState> {
  DonorSearchCardBloc() : super(DonorSearchCardState()) {
    on<SelectState>((event, emit) {
      emit(state.copyWith(
        selectedState: () => event.state,
        selectedDistrict: () => null,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<SelectDistrict>((event, emit) {
      emit(state.copyWith(
        selectedDistrict: () => event.district,
        selectedConstituency: () => null,
        selectedPanchayat: () => null,
      ));
    });

    on<SelectConstituency>((event, emit) {
      emit(state.copyWith(
        selectedConstituency: () => event.constituency,
        selectedPanchayat: () => null,
      ));
    });

    on<SelectPanchayat>((event, emit) {
      emit(state.copyWith(selectedPanchayat: () => event.panchayat));
    });

    on<ToggleBloodGroup>((event, emit) {
      final isAlreadySelected = state.selectedBloodGroup == event.group;
      emit(state.copyWith(
        selectedBloodGroup: () => isAlreadySelected ? null : event.group,
      ));
    });

    on<ClearFilters>((event, emit) {
      emit(DonorSearchCardState());
    });
  }
}
