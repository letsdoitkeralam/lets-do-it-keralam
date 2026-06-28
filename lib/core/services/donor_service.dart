import 'package:cloud_firestore/cloud_firestore.dart';
import '../../features/donor_registration/data/models/donor_model.dart';
import '../../features/auth/data/models/registered_user_model.dart';

class DonorService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ── registered_users — basic sign-up info (name, email, phone) ─────────────
  CollectionReference<Map<String, dynamic>> get _registeredUsersCollection =>
      _firestore.collection('registered_users');

  // ── donors — full donor profiles (blood group, age, location …) ────────────
  CollectionReference<Map<String, dynamic>> get _donorsCollection =>
      _firestore.collection('donors');

  // ---------------------------------------------------------------------------
  // Auth registration — stores only sign-up fields
  // ---------------------------------------------------------------------------
  Future<void> saveRegisteredUser(RegisteredUserModel user) async {
    try {
      await _registeredUsersCollection.doc(user.uid).set(user.toMap());
    } on FirebaseException catch (e) {
      throw 'Failed to save user: ${e.message}';
    } catch (_) {
      throw 'An unexpected error occurred while saving user.';
    }
  }

  // Read basic sign-up info (name, email, phone) from registered_users
  Future<RegisteredUserModel?> getRegisteredUser(String uid) async {
    try {
      final doc = await _registeredUsersCollection.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return RegisteredUserModel.fromMap(doc.data()!);
      }
      return null;
    } on FirebaseException catch (e) {
      throw 'Failed to retrieve user: ${e.message}';
    } catch (_) {
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Donor registration — saves to donors AND updates registered_users
  // ---------------------------------------------------------------------------
  Future<void> saveDonorProfile(DonorModel donor) async {
    try {
      // 1. Write full profile to the donors collection
      await _donorsCollection.doc(donor.donorId).set(donor.toMap());

      // 2. Patch the registered_users doc to mark this user as a donor
      //    Uses merge:true so existing fields (name, phone, email) are preserved
      await _registeredUsersCollection.doc(donor.donorId).set(
        {
          'isDonor': true,
          'registeredDonorId': donor.donorDisplayId,
        },
        SetOptions(merge: true),
      );
    } on FirebaseException catch (e) {
      throw 'Failed to save donor profile: ${e.message}';
    } catch (e) {
      throw 'An unexpected error occurred while saving donor profile.';
    }
  }

  // Fetch a donor profile from the donors collection by UID
  Future<DonorModel?> getDonorProfile(String uid) async {
    try {
      final doc = await _donorsCollection.doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return DonorModel.fromMap(doc.data()!);
      }
      return null;
    } on FirebaseException catch (e) {
      throw 'Failed to retrieve donor profile: ${e.message}';
    } catch (e) {
      throw 'An unexpected error occurred while loading donor profile.';
    }
  }

  // Check if the current user has completed donor registration
  Future<bool> isDonorRegistered(String uid) async {
    try {
      final doc = await _donorsCollection.doc(uid).get();
      return doc.exists;
    } catch (_) {
      return false;
    }
  }

  // Stream all donors from Firestore for real-time receiver listing
  Stream<List<DonorModel>> getDonorsStream() {
    return _donorsCollection.snapshots().map(
          (snapshot) =>
              snapshot.docs.map((doc) => DonorModel.fromMap(doc.data())).toList(),
        );
  }
}
