import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/auth/presentation/login/screens/login_screen.dart';
import 'package:blood_group/features/dashboard/presentation/screens/main_dashboard_screen.dart';

class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() => _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isEmailVerified = false;
  bool _canResendEmail = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    final user = FirebaseAuth.instance.currentUser;
    _isEmailVerified = user?.emailVerified ?? false;

    if (!_isEmailVerified) {
      _timer = Timer.periodic(
        const Duration(seconds: 4),
        (_) => _checkEmailVerified(),
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _checkEmailVerified() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      await user.reload();
      final reloadedUser = FirebaseAuth.instance.currentUser;

      if (reloadedUser != null && reloadedUser.emailVerified) {
        setState(() {
          _isEmailVerified = true;
        });
        _timer?.cancel();

        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) => const MainDashboardScreen()),
          );
        }
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    if (!_canResendEmail) return;

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.sendEmailVerification();
        setState(() {
          _canResendEmail = false;
        });

        Future.delayed(const Duration(seconds: 60), () {
          if (mounted) {
            setState(() {
              _canResendEmail = true;
            });
          }
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Verification email resent successfully!"),
              backgroundColor: Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Error: ${e.toString()}"),
            backgroundColor: AppColors.deepBloodRed,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _signOut() async {
    _timer?.cancel();
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.creamBackground,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.mail_outline_rounded,
                size: 100,
                color: AppColors.deepBloodRed,
              ),
              const SizedBox(height: 24),
              Text(
                "Verify your Email",
                style: AppTextStyles.screenTitle.copyWith(fontSize: 24),
              ),
              const SizedBox(height: 16),
              Text(
                "We have sent a verification link to your registered email address. Please check your inbox and verify to continue.",
                textAlign: TextAlign.center,
                style: AppTextStyles.cardBodyUnselected.copyWith(color: AppColors.textDark),
              ),
              const SizedBox(height: 40),
              ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.deepBloodRed,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded),
                label: const Text("Check Verification Status"),
                onPressed: _checkEmailVerified,
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.deepBloodRed,
                  side: const BorderSide(color: AppColors.deepBloodRed),
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.send_rounded),
                label: Text(_canResendEmail ? "Resend Verification Email" : "Wait 60s to Resend"),
                onPressed: _canResendEmail ? _resendVerificationEmail : null,
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: _signOut,
                child: Text(
                  "Use another account",
                  style: AppTextStyles.cardBodyUnselected.copyWith(
                    color: AppColors.textMedium,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
