import 'package:blood_group/features/complaints/data/models/complaint_model.dart';

class AdminComplaintsState {
  final List<ComplaintModel> complaints;
  final bool isLoading;
  final bool isSubmitting;
  final String? errorMessage;
  final String? successMessage;

  AdminComplaintsState({
    this.complaints = const [],
    this.isLoading = false,
    this.isSubmitting = false,
    this.errorMessage,
    this.successMessage,
  });

  AdminComplaintsState copyWith({
    List<ComplaintModel>? complaints,
    bool? isLoading,
    bool? isSubmitting,
    String? Function()? errorMessage,
    String? Function()? successMessage,
  }) {
    return AdminComplaintsState(
      complaints: complaints ?? this.complaints,
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
      successMessage: successMessage != null ? successMessage() : this.successMessage,
    );
  }
}
