import 'package:blood_group/features/complaints/data/models/complaint_model.dart';

abstract class AdminComplaintsEvent {}

class LoadComplaints extends AdminComplaintsEvent {}

class UpdateComplaintsList extends AdminComplaintsEvent {
  final List<ComplaintModel> complaints;
  UpdateComplaintsList(this.complaints);
}

class SendWarningMessage extends AdminComplaintsEvent {
  final String userId;
  final String message;
  final String complaintId;
  SendWarningMessage({
    required this.userId,
    required this.message,
    required this.complaintId,
  });
}

class ResolveComplaint extends AdminComplaintsEvent {
  final String complaintId;
  final String message;
  ResolveComplaint({required this.complaintId, required this.message});
}

class RemoveUserAccount extends AdminComplaintsEvent {
  final String userId;
  final String reason;
  RemoveUserAccount({required this.userId, required this.reason});
}

class ClearComplaintsStatus extends AdminComplaintsEvent {}
