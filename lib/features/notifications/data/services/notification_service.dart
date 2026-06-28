import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/utils/app_talker.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Requests notification permission.
  /// Returns true if granted (authorized/provisional), false otherwise.
  Future<bool> requestNotificationPermission() async {
    try {
      NotificationSettings settings = await _fcm.requestPermission(
        alert: true,
        announcement: false,
        badge: true,
        carPlay: false,
        criticalAlert: false,
        provisional: false,
        sound: true,
      );

      if (settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional) {
        AppTalker.info("NotificationPermission", "Notification permission granted.");
        return true;
      } else {
        AppTalker.warning("NotificationPermission", "Notification permission denied.");
        return false;
      }
    } catch (e) {
      AppTalker.error("NotificationPermission", "Error requesting notification permission: $e");
      return false;
    }
  }

  /// Obtains the FCM token and saves it to Firestore for the logged-in user.
  Future<String?> getAndSaveToken() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        AppTalker.warning("FCMToken", "Cannot save FCM token: No logged-in user.");
        return null;
      }

      // Request/validate permission
      bool hasPermission = await requestNotificationPermission();
      if (!hasPermission) {
        AppTalker.warning("FCMToken", "Cannot retrieve token: Permission denied.");
        return null;
      }

      String? token = await _fcm.getToken();
      if (token != null) {
        AppTalker.info("FCMToken", "FCM Token retrieved successfully: $token");
        await saveTokenToFirebase(user.uid, token);
        return token;
      } else {
        AppTalker.warning("FCMToken", "FCM token retrieved is null.");
      }
    } catch (e) {
      AppTalker.error("FCMToken", "Error in getAndSaveToken: $e");
    }
    return null;
  }

  /// Saves the FCM token to Firestore in the registered_users collection.
  Future<void> saveTokenToFirebase(String uid, String token) async {
    try {
      final userRef = _firestore.collection('registered_users').doc(uid);
      await userRef.set({'fcmToken': token}, SetOptions(merge: true));
      AppTalker.info("FCMTokenStore", "FCM Token successfully saved to registered_users.");
    } catch (e) {
      AppTalker.error("FCMTokenStore", "Error saving FCM Token to Firestore: $e");
    }
  }

  /// Checks if fcmToken is empty/null or permission is not given, and prompts/saves.
  /// This is used on app start or login to check/update settings.
  Future<void> checkAndPromptNotification() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      // 1. Check if token is empty in registered_users
      final doc = await _firestore
          .collection('registered_users')
          .doc(user.uid)
          .get();
      final currentTokenInDb = doc.data()?['fcmToken'];

      NotificationSettings settings = await _fcm.getNotificationSettings();
      bool permissionGiven =
          settings.authorizationStatus == AuthorizationStatus.authorized ||
          settings.authorizationStatus == AuthorizationStatus.provisional;

      if (currentTokenInDb == null ||
          currentTokenInDb.toString().trim().isEmpty ||
          !permissionGiven) {
        AppTalker.warning(
          "NotificationCheck",
          "FCM token is empty/null or notification permission is not granted. Requesting/saving token...",
        );
        await getAndSaveToken();
      }
    } catch (e) {
      AppTalker.error("NotificationCheck", "Error in checkAndPromptNotification: $e");
    }
  }
}
