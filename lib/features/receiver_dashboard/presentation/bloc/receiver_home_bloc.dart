import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/donor_service.dart';
import '../../../emergency_request/data/services/emergency_request_service.dart';
import 'receiver_home_event.dart';
import 'receiver_home_state.dart';

class ReceiverHomeBloc extends Bloc<ReceiverHomeEvent, ReceiverHomeState> {
  final DonorService _donorService = DonorService();
  final EmergencyRequestService _requestService = EmergencyRequestService();
  StreamSubscription? _donorSubscription;
  StreamSubscription? _requestSubscription;

  ReceiverHomeBloc() : super(ReceiverHomeState()) {
    on<LoadReceiverHomeData>((event, emit) {
      if (state.allDonors.isEmpty) {
        emit(state.copyWith(isLoadingDonors: true, visibleCount: 15));
      } else {
        emit(state.copyWith(visibleCount: 15));
      }
      
      _donorSubscription?.cancel();
      _donorSubscription = _donorService.getDonorsStream().listen(
        (donors) {
          add(DonorsUpdated(donors));
        },
        onError: (e) {
          add(DonorsError('Failed to load donors: $e'));
        },
      );

      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid != null) {
        _requestSubscription?.cancel();
        _requestSubscription = _requestService.streamActiveRequest(uid).listen(
          (activeReq) {
            add(ActiveRequestUpdated(activeReq?.toMap()));
          },
        );
      }
    });

    on<DonorsUpdated>((event, emit) {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      final filtered = event.donors.where((d) => d.donorId != uid).toList();
      emit(state.copyWith(
        allDonors: event.donors,
        filteredDonors: filtered,
        isLoadingDonors: false,
        donorLoadError: () => null,
      ));
    });

    on<DonorsError>((event, emit) {
      emit(state.copyWith(
        isLoadingDonors: false,
        donorLoadError: () => event.errorMessage,
      ));
    });

    on<ActiveRequestUpdated>((event, emit) {
      emit(state.copyWith(
        activeRequest: () => event.activeRequest,
      ));
    });

    on<ResolveActiveRequest>((event, emit) async {
      emit(state.copyWith(isResolvingRequest: true, errorMessage: () => null));
      try {
        await _requestService.resolveRequest(event.requestId);
      } catch (e) {
        emit(state.copyWith(errorMessage: () => "Failed to resolve request: $e"));
      } finally {
        emit(state.copyWith(isResolvingRequest: false));
      }
    });

    on<ClearErrorMessage>((event, emit) {
      emit(state.copyWith(errorMessage: () => null));
    });

    on<LoadMoreDonors>((event, emit) {
      emit(state.copyWith(visibleCount: state.visibleCount + 20));
    });
  }

  @override
  Future<void> close() {
    _donorSubscription?.cancel();
    _requestSubscription?.cancel();
    return super.close();
  }
}
