import '../../../donor_registration/data/models/donor_model.dart';

class ReceiverHomeState {
  final List<DonorModel> allDonors;
  final List<DonorModel> filteredDonors;
  final bool isLoadingDonors;
  final String? donorLoadError;
  final Map<String, dynamic>? activeRequest;
  final bool isResolvingRequest;
  final String? errorMessage;
  final int visibleCount;

  ReceiverHomeState({
    this.allDonors = const [],
    this.filteredDonors = const [],
    this.isLoadingDonors = true,
    this.donorLoadError,
    this.activeRequest,
    this.isResolvingRequest = false,
    this.errorMessage,
    this.visibleCount = 15,
  });

  ReceiverHomeState copyWith({
    List<DonorModel>? allDonors,
    List<DonorModel>? filteredDonors,
    bool? isLoadingDonors,
    String? Function()? donorLoadError,
    Map<String, dynamic>? Function()? activeRequest,
    bool? isResolvingRequest,
    String? Function()? errorMessage,
    int? visibleCount,
  }) {
    return ReceiverHomeState(
      allDonors: allDonors ?? this.allDonors,
      filteredDonors: filteredDonors ?? this.filteredDonors,
      isLoadingDonors: isLoadingDonors ?? this.isLoadingDonors,
      donorLoadError: donorLoadError != null ? donorLoadError() : this.donorLoadError,
      activeRequest: activeRequest != null ? activeRequest() : this.activeRequest,
      isResolvingRequest: isResolvingRequest ?? this.isResolvingRequest,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      visibleCount: visibleCount ?? this.visibleCount,
    );
  }
}
