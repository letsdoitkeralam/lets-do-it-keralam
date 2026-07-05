import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:onesignal_flutter/onesignal_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/app_talker.dart';
import '../../presentation/screens/notifications_screen.dart';

class OneSignalService {
  static final OneSignalService _instance = OneSignalService._internal();
  factory OneSignalService() => _instance;
  OneSignalService._internal();

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  String? _appId;
  String? _restApiKey;

  String get appId => _appId ?? "";
  String get restApiKey => _restApiKey ?? "";

  /// Initialize OneSignal SDK, request permissions, and set up event listeners.
  /// Fetches credentials dynamically from Firestore "onesignalkey" collection.
  Future<void> initialize() async {
    try {
      AppTalker.info("OneSignalInit", "Fetching OneSignal keys from Firestore...");

      final snapshot = await FirebaseFirestore.instance
          .collection('onesignalkey')
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        AppTalker.warning("OneSignalInit", "No document found in 'onesignalkey' collection.");
        return;
      }

      final data = snapshot.docs.first.data();
      _appId = data['appId']?.toString() ?? 
               data['appid']?.toString() ?? 
               data['app_id']?.toString();
      _restApiKey = data['restApiKey']?.toString() ?? 
                    data['restapikey']?.toString() ?? 
                    data['rest_api_key']?.toString();

      if (_appId == null || _appId!.isEmpty) {
        AppTalker.warning("OneSignalInit", "OneSignal appId is empty or missing in Firestore.");
        return;
      }

      AppTalker.info("OneSignalInit", "Keys retrieved successfully. AppId: $_appId");

      // Set debug log level
      OneSignal.Debug.setLogLevel(OSLogLevel.verbose);

      // Initialize
      OneSignal.initialize(_appId!);

      // Request permissions
      OneSignal.Notifications.requestPermission(true);

      // Setup Listeners
      OneSignal.Notifications.addForegroundWillDisplayListener((event) {
        final notification = event.notification;
        // Print notification payload in green color as requested
        AppTalker.notification(
          "Foreground Notification Received",
          "Title: ${notification.title}\nBody: ${notification.body}\nAdditional Data: ${notification.additionalData}",
        );
      });

      OneSignal.Notifications.addClickListener((event) {
        final notification = event.notification;
        // Print notification payload in green color as requested
        AppTalker.notification(
          "Notification Clicked",
          "Title: ${notification.title}\nBody: ${notification.body}\nAdditional Data: ${notification.additionalData}",
        );

        // Navigate to Notifications screen
        _navigateToNotificationsScreen();
      });

      // Automatically sync auth state to link OneSignal user with Firebase UID
      FirebaseAuth.instance.authStateChanges().listen((user) {
        if (user != null) {
          loginUser(user.uid);
        } else {
          logoutUser();
        }
      });
    } catch (e) {
      AppTalker.error("OneSignalInit", "Failed to initialize OneSignal: $e");
    }
  }

  /// Map user Firebase UID as OneSignal External User ID
  Future<void> loginUser(String uid) async {
    try {
      await OneSignal.login(uid);
      AppTalker.info("OneSignalLogin", "Successfully logged in user: $uid to OneSignal");
    } catch (e) {
      AppTalker.error("OneSignalLogin", "Failed to login user to OneSignal: $e");
    }
  }

  /// Remove user mapping from OneSignal
  Future<void> logoutUser() async {
    try {
      await OneSignal.logout();
      AppTalker.info("OneSignalLogout", "Successfully logged out from OneSignal");
    } catch (e) {
      AppTalker.error("OneSignalLogout", "Failed to logout user from OneSignal: $e");
    }
  }

  /// Send a broadcast notification to all users using OneSignal REST API.
  Future<void> sendBroadcastNotification({
    required String title,
    required String body,
  }) async {
    if (_appId == null || _restApiKey == null) {
      throw Exception("OneSignal keys are not initialized yet. Please check Firestore 'onesignalkey' collection.");
    }

    try {
      final url = Uri.parse("https://onesignal.com/api/v1/notifications");
      final headers = {
        "Content-Type": "application/json; charset=utf-8",
        "Authorization": "Basic $_restApiKey",
      };

      final payload = {
        "app_id": _appId,
        "headings": {"en": title.trim()},
        "contents": {"en": body.trim()},
        "included_segments": ["All"],
      };

      AppTalker.info("OneSignalBroadcast", "Sending broadcast notification via OneSignal...");
      
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> respMap = jsonDecode(response.body);
        if (respMap.containsKey('errors')) {
          final errs = respMap['errors'];
          if (errs is List && errs.isNotEmpty) {
            throw Exception(errs.join(', '));
          } else if (errs != null) {
            throw Exception(errs.toString());
          }
        }
        AppTalker.notification(
          "Broadcast Sent Successfully",
          "Title: $title\nBody: $body\nResponse: ${response.body}",
        );
      } else {
        throw Exception(
          "HTTP ${response.statusCode}: ${response.body}",
        );
      }
    } catch (e) {
      AppTalker.error("OneSignalBroadcast", "Error sending broadcast: $e");
      rethrow;
    }
  }

  /// Send a targeted notification to a specific user (by Firebase UID) using OneSignal REST API.
  Future<void> sendTargetedNotification({
    required String targetUserId,
    required String title,
    required String body,
  }) async {
    if (_appId == null || _restApiKey == null) {
      throw Exception("OneSignal keys are not initialized yet. Please check Firestore 'onesignalkey' collection.");
    }

    try {
      final url = Uri.parse("https://onesignal.com/api/v1/notifications");
      final headers = {
        "Content-Type": "application/json; charset=utf-8",
        "Authorization": "Basic $_restApiKey",
      };

      final payload = {
        "app_id": _appId,
        "headings": {"en": title.trim()},
        "contents": {"en": body.trim()},
        "include_aliases": {
          "external_id": [targetUserId],
        },
        "target_channel": "push",
      };

      AppTalker.info("OneSignalTargeted", "Sending targeted notification to user $targetUserId...");
      
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> respMap = jsonDecode(response.body);
        if (respMap.containsKey('errors')) {
          final errs = respMap['errors'];
          if (errs is List && errs.isNotEmpty) {
            throw Exception(errs.join(', '));
          } else if (errs != null) {
            throw Exception(errs.toString());
          }
        }
        AppTalker.notification(
          "Targeted Notification Sent",
          "Target User: $targetUserId\nTitle: $title\nBody: $body\nResponse: ${response.body}",
        );
      } else {
        throw Exception(
          "HTTP ${response.statusCode}: ${response.body}",
        );
      }
    } catch (e) {
      AppTalker.error("OneSignalTargeted", "Error sending targeted notification: $e");
      rethrow;
    }
  }

  /// Send a targeted notification to a list of specific users (by Firebase UIDs) using OneSignal REST API.
  Future<void> sendTargetedNotificationToUsers({
    required List<String> targetUserIds,
    required String title,
    required String body,
  }) async {
    if (targetUserIds.isEmpty) return;

    if (_appId == null || _restApiKey == null) {
      throw Exception("OneSignal keys are not initialized yet. Please check Firestore 'onesignalkey' collection.");
    }

    try {
      final url = Uri.parse("https://onesignal.com/api/v1/notifications");
      final headers = {
        "Content-Type": "application/json; charset=utf-8",
        "Authorization": "Basic $_restApiKey",
      };

      final payload = {
        "app_id": _appId,
        "headings": {"en": title.trim()},
        "contents": {"en": body.trim()},
        "include_aliases": {
          "external_id": targetUserIds,
        },
        "target_channel": "push",
      };

      AppTalker.info("OneSignalTargetedGroup", "Sending targeted notification to ${targetUserIds.length} users...");
      
      final response = await http.post(
        url,
        headers: headers,
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> respMap = jsonDecode(response.body);
        if (respMap.containsKey('errors')) {
          final errs = respMap['errors'];
          if (errs is List && errs.isNotEmpty) {
            throw Exception(errs.join(', '));
          } else if (errs != null) {
            throw Exception(errs.toString());
          }
        }
        AppTalker.notification(
          "Targeted Group Notification Sent",
          "Target User Count: ${targetUserIds.length}\nTitle: $title\nBody: $body\nResponse: ${response.body}",
        );
      } else {
        throw Exception(
          "HTTP ${response.statusCode}: ${response.body}",
        );
      }
    } catch (e) {
      AppTalker.error("OneSignalTargetedGroup", "Error sending group notification: $e");
      rethrow;
    }
  }

  /// Navigates to the Notifications screen.
  /// If the app is launched from a closed state, it retries until the navigator state is ready.
  void _navigateToNotificationsScreen() {
    _tryNavigate();
  }

  void _tryNavigate({int retries = 0}) {
    final state = navigatorKey.currentState;
    if (state != null) {
      state.push(
        MaterialPageRoute(
          builder: (context) => const NotificationsScreen(),
        ),
      );
      AppTalker.info("OneSignalNavigation", "Navigated to NotificationsScreen successfully.");
    } else if (retries < 10) {
      // Retry every 500ms up to 10 times (5 seconds total)
      Future.delayed(const Duration(milliseconds: 500), () {
        _tryNavigate(retries: retries + 1);
      });
    } else {
      AppTalker.error("OneSignalNavigation", "Could not navigate to NotificationsScreen: NavigatorState is null.");
    }
  }
}
