import 'package:connectivity_plus/connectivity_plus.dart';

abstract class NetworkEvent {}

class CheckInitialConnectivity extends NetworkEvent {}

class UpdateConnectionStatus extends NetworkEvent {
  final List<ConnectivityResult> results;
  UpdateConnectionStatus(this.results);
}

class RetryConnectivityCheck extends NetworkEvent {}

class ClearNetworkSnackbarTrigger extends NetworkEvent {}
