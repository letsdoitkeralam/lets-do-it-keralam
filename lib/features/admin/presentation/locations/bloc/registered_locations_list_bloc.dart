import 'package:flutter_bloc/flutter_bloc.dart';
import 'registered_locations_list_event.dart';
import 'registered_locations_list_state.dart';

class RegisteredLocationsListBloc extends Bloc<RegisteredLocationsListEvent,
    RegisteredLocationsListState> {
  RegisteredLocationsListBloc() : super(RegisteredLocationsListState()) {
    on<UpdateListSearchQuery>((event, emit) {
      emit(state.copyWith(
        searchQuery: event.query,
        visibleCount: 15,
      ));
    });

    on<LoadMoreLocations>((event, emit) {
      emit(state.copyWith(visibleCount: state.visibleCount + 15));
    });

    on<ResetVisibleCount>((event, emit) {
      emit(state.copyWith(visibleCount: 15));
    });
  }
}
