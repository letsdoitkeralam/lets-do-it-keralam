import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'network_event.dart';
import 'network_state.dart';

class NetworkBloc extends Bloc<NetworkEvent, NetworkState> {
  StreamSubscription<List<ConnectivityResult>>? _subscription;

  NetworkBloc() : super(NetworkState()) {
    on<CheckInitialConnectivity>((event, emit) async {
      final results = await Connectivity().checkConnectivity();
      _handleConnectionUpdate(results, emit);
      _subscription?.cancel();
      _subscription = Connectivity().onConnectivityChanged.listen((results) {
        add(UpdateConnectionStatus(results));
      });
    });

    on<UpdateConnectionStatus>((event, emit) {
      _handleConnectionUpdate(event.results, emit);
    });

    on<RetryConnectivityCheck>((event, emit) async {
      if (state.isChecking) return;
      emit(state.copyWith(isChecking: true, showStillOfflineSnackbar: false));

      await Future.delayed(const Duration(milliseconds: 800));
      final results = await Connectivity().checkConnectivity();
      final offline =
          results.isEmpty || results.contains(ConnectivityResult.none);
      final isConnected = !offline;

      emit(state.copyWith(
        isChecking: false,
        isConnected: isConnected,
        showStillOfflineSnackbar: !isConnected,
      ));
    });

    on<ClearNetworkSnackbarTrigger>((event, emit) {
      emit(state.copyWith(showStillOfflineSnackbar: false));
    });
  }

  void _handleConnectionUpdate(
    List<ConnectivityResult> results,
    Emitter<NetworkState> emit,
  ) {
    final offline =
        results.isEmpty || results.contains(ConnectivityResult.none);
    final isConnected = !offline;
    if (state.isConnected != isConnected) {
      emit(state.copyWith(isConnected: isConnected));
    }
  }

  @override
  Future<void> close() {
    _subscription?.cancel();
    return super.close();
  }
}
