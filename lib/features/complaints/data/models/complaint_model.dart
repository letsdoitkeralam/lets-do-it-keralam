class ComplaintModel {
  final String id;
  final String reportedBy;
  final String reportedDonorId;
  final String reason;
  final DateTime createdAt;
  final Map<String, dynamic> donorDetails;
  final Map<String, dynamic> reporterDetails;
  final bool resolved;
  final String status; // 'active', 'solved', 'removed'
  final String? actionMessage;

  ComplaintModel({
    required this.id,
    required this.reportedBy,
    required this.reportedDonorId,
    required this.reason,
    required this.createdAt,
    required this.donorDetails,
    this.reporterDetails = const {},
    this.resolved = false,
    this.status = 'active',
    this.actionMessage,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'reportedBy': reportedBy,
      'reportedDonorId': reportedDonorId,
      'reason': reason,
      'createdAt': createdAt.toIso8601String(),
      'donorDetails': donorDetails,
      'reporterDetails': reporterDetails,
      'resolved': resolved,
      'status': status,
      'actionMessage': actionMessage,
    };
  }

  factory ComplaintModel.fromMap(Map<String, dynamic> map) {
    return ComplaintModel(
      id: map['id'] ?? '',
      reportedBy: map['reportedBy'] ?? '',
      reportedDonorId: map['reportedDonorId'] ?? '',
      reason: map['reason'] ?? '',
      createdAt: map['createdAt'] != null
          ? DateTime.tryParse(map['createdAt'].toString()) ?? DateTime.now()
          : DateTime.now(),
      donorDetails: map['donorDetails'] ?? {},
      reporterDetails: map['reporterDetails'] ?? {},
      resolved: map['resolved'] ?? false,
      status: map['status'] ?? 'active',
      actionMessage: map['actionMessage'],
    );
  }
}
