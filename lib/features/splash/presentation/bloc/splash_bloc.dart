import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../core/services/donor_service.dart';
import '../../../admin/data/services/admin_service.dart';
import '../../../notifications/data/services/notification_service.dart';
import 'splash_event.dart';
import 'splash_state.dart';

class SplashBloc extends Bloc<SplashEvent, SplashState> {
  Timer? _progressTimer;

  SplashBloc() : super(SplashState()) {
    on<InitSplash>((event, emit) async {
      // 1. Request notification permission initially when app opens
      try {
        await NotificationService().requestNotificationPermission();
      } catch (e) {
        // request notification permission fails silently in some environments
      }

      // 2. Start progress animation over 3 seconds
      const totalSteps = 60;
      const stepDuration = Duration(milliseconds: 3000 ~/ totalSteps);
      int currentStep = 0;

      final completer = Completer<void>();

      _progressTimer = Timer.periodic(stepDuration, (timer) async {
        currentStep++;
        add(IncrementProgress(currentStep / totalSteps));

        if (currentStep >= totalSteps) {
          timer.cancel();
          completer.complete();
        }
      });

      await completer.future;

      // 3. Navigate to appropriate screen
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        try {
          await user.reload();
        } catch (_) {}
        final currentUser = FirebaseAuth.instance.currentUser;
        if (currentUser != null && !currentUser.emailVerified) {
          emit(state.copyWith(target: SplashNavigationTarget.emailVerification));
          return;
        }

        final emailToCheck = currentUser?.email;
        if (emailToCheck != null) {
          final bool isAdminUser =
              await AdminService.instance.isAdmin(emailToCheck);
          if (isAdminUser) {
            emit(state.copyWith(target: SplashNavigationTarget.adminDashboard));
            return;
          }
        }

        try {
          final donor = await DonorService().getDonorProfile(currentUser!.uid);
          emit(state.copyWith(
            target: SplashNavigationTarget.mainDashboardWithDonor,
            donor: () => donor,
          ));
        } catch (e) {
          emit(state.copyWith(
              target: SplashNavigationTarget.mainDashboardWithoutDonor));
        }
      } else {
        emit(state.copyWith(target: SplashNavigationTarget.login));
      }
    });

    on<IncrementProgress>((event, emit) {
      emit(state.copyWith(progress: event.progress));
    });
  }

  @override
  Future<void> close() {
    _progressTimer?.cancel();
    return super.close();
  }
}
