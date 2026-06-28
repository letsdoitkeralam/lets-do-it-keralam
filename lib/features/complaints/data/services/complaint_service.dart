import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/complaint_model.dart';
import '../../../../core/utils/app_talker.dart';

class ComplaintService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> submitComplaint(ComplaintModel complaint) async {
    try {
      AppTalker.info("Submit Complaint", "Submitting complaint: ${complaint.id} by ${complaint.reportedBy} on ${complaint.reportedDonorId}");
      await _firestore
          .collection('complaints')
          .doc(complaint.id)
          .set(complaint.toMap());
    } catch (e, stackTrace) {
      AppTalker.error("Failed to submit complaint", e, stackTrace);
      rethrow;
    }
  }
}
