import 'package:blood_group/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/constants/colors.dart';
import 'core/network/network_observer.dart';
import 'core/services/location_service.dart';
import 'features/notifications/data/services/onesignal_service.dart';
import 'features/splash/presentation/screens/splash_screen.dart';

void main() async {
  // Ensure bindings are initialized
  WidgetsFlutterBinding.ensureInitialized();

  // Set system navigation and status bar style for a seamless look
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          Brightness.dark, // Black status icons over transparent status bar
      statusBarBrightness: Brightness.light, // iOS light theme status bar
      systemNavigationBarColor: AppColors.creamBackground,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await LocationService.init();
  
  // Initialize OneSignal Service
  OneSignalService().initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: OneSignalService().navigatorKey,
      title: 'Lets do it keralam',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.creamBackground,
        primaryColor: AppColors.bloodRed,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.bloodRed,
          primary: AppColors.bloodRed,
          secondary: AppColors.deepBloodRed,
          surface: AppColors.creamCard,
          error: Colors.redAccent,
        ),
      ),
      builder: (context, child) {
        return NetworkObserver(child: child!);
      },
      home: const SplashScreen(),
    );
  }
}
