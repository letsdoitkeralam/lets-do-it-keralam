import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/emergency_request_model.dart';

class EmergencyRequestService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _requestsCollection =>
      _firestore.collection('emergency_requests');

  // Create a new emergency request
  Future<void> createRequest(EmergencyRequestModel request) async {
    try {
      await _requestsCollection.doc(request.id).set(request.toMap());
    } on FirebaseException catch (e) {
      throw 'Failed to create emergency request: ${e.message}';
    } catch (_) {
      throw 'An unexpected error occurred while broadcasting emergency request.';
    }
  }

  // Resolve / Close an emergency request
  Future<void> resolveRequest(String requestId) async {
    try {
      await _requestsCollection.doc(requestId).update({'resolved': true});
    } on FirebaseException catch (e) {
      throw 'Failed to resolve request: ${e.message}';
    } catch (_) {
      throw 'An unexpected error occurred while resolving request.';
    }
  }

  // Get active emergency request for user (non-resolved)
  Future<EmergencyRequestModel?> getActiveRequest(String userId) async {
    try {
      final querySnapshot = await _requestsCollection
          .where('userId', isEqualTo: userId)
          .where('resolved', isEqualTo: false)
          .limit(1)
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        return EmergencyRequestModel.fromMap(querySnapshot.docs.first.data());
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // Stream active emergency requests for a user
  Stream<EmergencyRequestModel?> streamActiveRequest(String userId) {
    return _requestsCollection
        .where('userId', isEqualTo: userId)
        .where('resolved', isEqualTo: false)
        .limit(1)
        .snapshots()
        .map((snapshot) {
          if (snapshot.docs.isNotEmpty) {
            return EmergencyRequestModel.fromMap(snapshot.docs.first.data());
          }
          return null;
        });
  }

  // Stream all emergency requests, sorted by latest first
  Stream<List<EmergencyRequestModel>> getAllRequestsStream() {
    return _requestsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EmergencyRequestModel.fromMap(doc.data()))
            .toList());
  }
}
