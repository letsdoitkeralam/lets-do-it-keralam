import 'dart:async';
import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import '../constants/colors.dart';
import '../constants/text_styles.dart';

/// A global wrapper widget that monitors internet connectivity and blocks
/// interaction with a premium custom overlay when offline.
class NetworkObserver extends StatefulWidget {
  final Widget child;

  const NetworkObserver({super.key, required this.child});

  @override
  State<NetworkObserver> createState() => _NetworkObserverState();
}

class _NetworkObserverState extends State<NetworkObserver> {
  late final StreamSubscription<List<ConnectivityResult>> _subscription;
  bool _isConnected = true;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    // 1. Initial check
    _checkInitialConnectivity();

    // 2. Listen for real-time updates
    _subscription = Connectivity().onConnectivityChanged.listen(_updateConnectionStatus);
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  Future<void> _checkInitialConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    _updateConnectionStatus(results);
  }

  void _updateConnectionStatus(List<ConnectivityResult> results) {
    // If the list is empty or only contains 'none', we are offline
    final offline = results.isEmpty || results.contains(ConnectivityResult.none);
    if (_isConnected == offline) {
      setState(() {
        _isConnected = !offline;
      });
    }
  }

  Future<void> _retryConnection() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    // Simulate a brief check animation for a better user feel
    await Future.delayed(const Duration(milliseconds: 800));
    final results = await Connectivity().checkConnectivity();
    _updateConnectionStatus(results);

    setState(() => _isChecking = false);

    if (!mounted) return;
    if (!_isConnected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Still offline. Please check your connection.',
            style: AppTextStyles.cardBodySelected.copyWith(
              color: AppColors.creamBackground,
            ),
          ),
          backgroundColor: AppColors.deepBloodRed,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // The main application content
        widget.child,

        // The custom "No Internet" Dialog Overlay
        if (!_isConnected)
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.65), // Smooth dim overlay
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0.8, end: 1.0),
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.elasticOut,
                  builder: (context, scale, child) {
                    return Transform.scale(
                      scale: scale,
                      child: child,
                    );
                  },
                  child: Dialog(
                    elevation: 16,
                    backgroundColor: AppColors.creamBackground,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(28),
                      side: const BorderSide(color: AppColors.creamAccent, width: 2),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(28.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Circular Warning Icon
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: AppColors.softRose,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AppColors.coralRed.withOpacity(0.2),
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.wifi_off_rounded,
                              size: 48,
                              color: AppColors.deepBloodRed,
                            ),
                          ),
                          const SizedBox(height: 24),

                          // Dialog Title
                          Text(
                            'No Connection',
                            style: AppTextStyles.screenTitle.copyWith(
                              fontSize: 22,
                              color: AppColors.darkCrimson,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 12),

                          // Dialog Body Description
                          Text(
                            'Your internet connection is currently unavailable. Please verify your settings and try again.',
                            style: AppTextStyles.screenSubtitle.copyWith(
                              color: AppColors.textMedium,
                              fontSize: 14,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 32),

                          // Action Retry Button
                          SizedBox(
                            width: double.infinity,
                            height: 52,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.deepBloodRed,
                                foregroundColor: AppColors.creamBackground,
                                elevation: 4,
                                shadowColor: AppColors.deepBloodRed.withOpacity(0.3),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              onPressed: _isChecking ? null : _retryConnection,
                              child: _isChecking
                                  ? const SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        color: Colors.white,
                                        strokeWidth: 2.5,
                                      ),
                                    )
                                  : Text(
                                      'RETRY',
                                      style: AppTextStyles.primaryButtonText.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
