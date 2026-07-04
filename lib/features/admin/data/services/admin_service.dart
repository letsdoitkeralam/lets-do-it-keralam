import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/location_service.dart';
import '../../../complaints/data/models/complaint_model.dart';

class AdminService {
  AdminService._();
  static final AdminService instance = AdminService._();

  /// Verify if the user with the given email has administrative rights.
  Future<bool> isAdmin(String email) async {
    if (email.trim().isEmpty) return false;
    final String cleanEmail = email.trim().toLowerCase();

    // Check by Document ID matching the email
    try {
      final docById = await FirebaseFirestore.instance
          .collection('admin')
          .doc(cleanEmail)
          .get();
      if (docById.exists) return true;
    } catch (_) {}

    // Check if any document contains email field equal to cleanEmail
    try {
      final queryByEmail = await FirebaseFirestore.instance
          .collection('admin')
          .where('email', isEqualTo: cleanEmail)
          .limit(1)
          .get();
      if (queryByEmail.docs.isNotEmpty) return true;
    } catch (_) {}

    // Check with the original trimmed email in case of exact match
    try {
      final queryByOriginalEmail = await FirebaseFirestore.instance
          .collection('admin')
          .where('email', isEqualTo: email.trim())
          .limit(1)
          .get();
      if (queryByOriginalEmail.docs.isNotEmpty) return true;
    } catch (_) {}

    return false;
  }

  /// Verify admin email and password credentials from Firestore.
  Future<bool> verifyAdminCredentials(String email, String password) async {
    if (email.trim().isEmpty || password.isEmpty) return false;
    final String cleanEmail = email.trim().toLowerCase();

    // Check by Document ID matching the email
    try {
      final docById = await FirebaseFirestore.instance
          .collection('admin')
          .doc(cleanEmail)
          .get();
      if (docById.exists) {
        final data = docById.data();
        if (data != null && data['password']?.toString() == password) {
          return true;
        }
      }
    } catch (e) {
      print('AdminService: docById error: $e');
    }

    // Check if any document contains email field equal to cleanEmail
    try {
      final queryByEmail = await FirebaseFirestore.instance
          .collection('admin')
          .where('email', isEqualTo: cleanEmail)
          .get();
      for (var doc in queryByEmail.docs) {
        final data = doc.data();
        if (data['password']?.toString() == password) {
          return true;
        }
      }
    } catch (e) {
      print('AdminService: queryByEmail error: $e');
    }

    // Check with the original trimmed email in case of exact match
    try {
      final queryByOriginalEmail = await FirebaseFirestore.instance
          .collection('admin')
          .where('email', isEqualTo: email.trim())
          .get();
      for (var doc in queryByOriginalEmail.docs) {
        final data = doc.data();
        if (data['password']?.toString() == password) {
          return true;
        }
      }
    } catch (e) {
      print('AdminService: queryByOriginalEmail error: $e');
    }

    return false;
  }

  /// Get real-time stats count from users, donors, and complaints collection.
  Future<Map<String, int>> getStats() async {
    try {
      final usersCount = await FirebaseFirestore.instance.collection('registered_users').count().get();
      final donorsCount = await FirebaseFirestore.instance.collection('donors').count().get();
      final complaintsCount = await FirebaseFirestore.instance.collection('complaints').count().get();
      return {
        'registered_users': usersCount.count ?? 0,
        'donors': donorsCount.count ?? 0,
        'complaints': complaintsCount.count ?? 0,
      };
    } catch (e) {
      return {
        'registered_users': 0,
        'donors': 0,
        'complaints': 0,
      };
    }
  }

  /// Stream of all complaints submitted by users, sorted by latest first.
  Stream<List<ComplaintModel>> getComplaintsStream() {
    return FirebaseFirestore.instance
        .collection('complaints')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ComplaintModel.fromMap(doc.data()))
            .toList());
  }

  /// Send broadcast/push notifications to all users by adding it to Firestore.
  Future<void> sendBroadcastNotification(String title, String body) async {
    final docId = FirebaseFirestore.instance.collection('broadcast_notifications').doc().id;
    await FirebaseFirestore.instance.collection('broadcast_notifications').doc(docId).set({
      'id': docId,
      'title': title.trim(),
      'body': body.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    });
  }

  /// Stream of sent notifications.
  /// Each document now includes 'docId' and 'isRead' fields.
  Stream<List<Map<String, dynamic>>> getBroadcastNotificationsStream() {
    return FirebaseFirestore.instance
        .collection('broadcast_notifications')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) {
              final data = doc.data();
              data['docId'] = doc.id;
              // Ensure isRead field exists; defaults to false if missing
              data['isRead'] = data['isRead'] ?? false;
              return data;
            }).toList());
  }

  /// Mark a single notification as read by updating 'isRead' field directly
  /// on the broadcast_notifications document.
  Future<void> markNotificationRead(String docId) async {
    await FirebaseFirestore.instance
        .collection('broadcast_notifications')
        .doc(docId)
        .update({'isRead': true});
  }

  /// Mark all notifications as read by batch-updating 'isRead' on each doc.
  Future<void> markAllNotificationsRead(List<String> docIds) async {
    final batch = FirebaseFirestore.instance.batch();
    for (final id in docIds) {
      final ref = FirebaseFirestore.instance
          .collection('broadcast_notifications')
          .doc(id);
      batch.update(ref, {'isRead': true});
    }
    await batch.commit();
  }

  /// Add a custom location to Firestore and sync the cache.
  Future<void> addCustomLocation({
    required String state,
    required String district,
    required String constituency,
    required String panchayat,
  }) async {
    final docId = FirebaseFirestore.instance.collection('location').doc().id;
    await FirebaseFirestore.instance.collection('location').doc(docId).set({
      'id': docId,
      'state': state.trim(),
      'district': district.trim(),
      'constituency': constituency.trim(),
      'panchayat': panchayat.trim(),
      'createdAt': DateTime.now().toIso8601String(),
    });
    // Immediately initialize to update the in-memory locations map
    await LocationService.init();
  }

  /// Delete a location entry from Firestore collections and sync cache.
  Future<void> deleteLocation({
    required String state,
    String? district,
    String? constituency,
    String? panchayat,
  }) async {
    final collections = ['location', 'locations', 'custom_locations'];
    for (final collectionName in collections) {
      try {
        var queryBuilder = FirebaseFirestore.instance
            .collection(collectionName)
            .where('state', isEqualTo: state.trim());

        if (district != null) {
          queryBuilder = queryBuilder.where('district', isEqualTo: district.trim());
        }
        if (constituency != null) {
          queryBuilder = queryBuilder.where('constituency', isEqualTo: constituency.trim());
        }
        if (panchayat != null) {
          queryBuilder = queryBuilder.where('panchayat', isEqualTo: panchayat.trim());
        }

        final query = await queryBuilder.get();
        for (var doc in query.docs) {
          await doc.reference.delete();
        }
      } catch (_) {}
    }
    // Re-initialize to update the in-memory locations map
    await LocationService.init();
  }
}
