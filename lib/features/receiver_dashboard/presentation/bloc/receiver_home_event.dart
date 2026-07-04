import '../../../donor_registration/data/models/donor_model.dart';

abstract class ReceiverHomeEvent {}

class LoadReceiverHomeData extends ReceiverHomeEvent {}

class DonorsUpdated extends ReceiverHomeEvent {
  final List<DonorModel> donors;
  DonorsUpdated(this.donors);
}

class DonorsError extends ReceiverHomeEvent {
  final String errorMessage;
  DonorsError(this.errorMessage);
}

class ActiveRequestUpdated extends ReceiverHomeEvent {
  final Map<String, dynamic>? activeRequest;
  ActiveRequestUpdated(this.activeRequest);
}

class ResolveActiveRequest extends ReceiverHomeEvent {
  final String requestId;
  ResolveActiveRequest(this.requestId);
}

class ClearErrorMessage extends ReceiverHomeEvent {}

class LoadMoreDonors extends ReceiverHomeEvent {}

