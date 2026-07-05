// ignore_for_file: deprecated_member_use

import 'package:blood_group/features/admin/presentation/dashboard/screens/admin_dashboard_screen.dart';
import 'package:blood_group/features/auth/presentation/login/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/text_styles.dart';
import 'package:blood_group/features/auth/presentation/screens/email_verification_screen.dart';
import '../../../../core/widgets/custom_page_route.dart';
import '../../../dashboard/presentation/screens/main_dashboard_screen.dart';
import '../bloc/splash_bloc.dart';
import '../bloc/splash_event.dart';
import '../bloc/splash_state.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rippleController;
  late AnimationController _contentController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rippleScaleAnimation;
  late Animation<double> _rippleOpacityAnimation;
  late Animation<double> _fadeSlideAnimation;

  @override
  void initState() {
    super.initState();

    // Pulse animation for the main blood drop
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Ripple wave animation surrounding the blood drop
    _rippleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();

    _rippleScaleAnimation = Tween<double>(begin: 1.0, end: 2.3).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    _rippleOpacityAnimation = Tween<double>(begin: 0.4, end: 0.0).animate(
      CurvedAnimation(parent: _rippleController, curve: Curves.easeOut),
    );

    // Content fade-in & slide-up animation
    _contentController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeSlideAnimation = Tween<double>(begin: 30.0, end: 0.0).animate(
      CurvedAnimation(parent: _contentController, curve: Curves.easeOutCubic),
    );

    // Start content animation with a slight delay
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _contentController.forward();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rippleController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SplashBloc()..add(InitSplash()),
      child: BlocConsumer<SplashBloc, SplashState>(
        listener: (context, state) {
          if (state.target == SplashNavigationTarget.adminDashboard) {
            Navigator.of(context).pushReplacement(
              FadeScalePageRoute(child: const AdminDashboardScreen()),
            );
          } else if (state.target ==
              SplashNavigationTarget.mainDashboardWithDonor) {
            Navigator.of(context).pushReplacement(
              FadeScalePageRoute(
                child: MainDashboardScreen(donor: state.donor),
              ),
            );
          } else if (state.target ==
              SplashNavigationTarget.mainDashboardWithoutDonor) {
            Navigator.of(context).pushReplacement(
              FadeScalePageRoute(child: const MainDashboardScreen()),
            );
          } else if (state.target == SplashNavigationTarget.login) {
            Navigator.of(context).pushReplacement(
              FadeScalePageRoute(child: const LoginScreen()),
            );
          } else if (state.target == SplashNavigationTarget.emailVerification) {
            Navigator.of(context).pushReplacement(
              FadeScalePageRoute(child: const EmailVerificationScreen()),
            );
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.creamBackground,
            body: Stack(
              children: [
                // Background soft aesthetic accents (fluid cell shapes)
                Positioned(
                  top: -100,
                  right: -100,
                  child: _buildDecorativeBubble(
                    180,
                    AppColors.softRose.withOpacity(0.5),
                  ),
                ),
                Positioned(
                  bottom: -80,
                  left: -80,
                  child: _buildDecorativeBubble(220, AppColors.creamAccent),
                ),
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.25,
                  left: -40,
                  child: _buildDecorativeBubble(
                    80,
                    AppColors.softRose.withOpacity(0.3),
                  ),
                ),

                // Main contents
                SafeArea(
                  child: SizedBox.expand(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const SizedBox(height: 40),

                        // Animated Droplet Graphic Section
                        Expanded(
                          child: Center(
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                // Ripple Ring 1 (Animated)
                                AnimatedBuilder(
                                  animation: _rippleController,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _rippleScaleAnimation.value,
                                      child: Opacity(
                                        opacity: _rippleOpacityAnimation.value,
                                        child: Container(
                                          width: 110,
                                          height: 110,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.bloodRed,
                                              width: 2.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // Ripple Ring 2 (Offset Animated)
                                AnimatedBuilder(
                                  animation: _rippleController,
                                  builder: (context, child) {
                                    double progress =
                                        (_rippleController.value + 0.5) % 1.0;
                                    double scale = 1.0 + (1.3 * progress);
                                    double opacity = 0.4 * (1.0 - progress);

                                    return Transform.scale(
                                      scale: scale,
                                      child: Opacity(
                                        opacity: opacity,
                                        child: Container(
                                          width: 110,
                                          height: 110,
                                          decoration: BoxDecoration(
                                            shape: BoxShape.circle,
                                            border: Border.all(
                                              color: AppColors.deepBloodRed,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),

                                // Glowing Drop Shadow backing the main drop
                                Container(
                                  width: 85,
                                  height: 85,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color: AppColors.deepBloodRed
                                            .withOpacity(0.25),
                                        blurRadius: 40,
                                        spreadRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),

                                AnimatedBuilder(
                                  animation: _pulseController,
                                  builder: (context, child) {
                                    return Transform.scale(
                                      scale: _pulseAnimation.value,
                                      child: Container(
                                        width: 120,
                                        height: 120,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: Colors.white,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.deepBloodRed
                                                  .withOpacity(0.2),
                                              blurRadius: 20,
                                              spreadRadius: 2,
                                            ),
                                          ],
                                        ),
                                        child: ClipOval(
                                          child: Image.asset(
                                            'assets/images/blood_logo.jpeg',
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        // Brand name and Tagline Section
                        AnimatedBuilder(
                          animation: _contentController,
                          builder: (context, child) {
                            return Opacity(
                              opacity: _contentController.value,
                              child: Transform.translate(
                                offset: Offset(0, _fadeSlideAnimation.value),
                                child: child,
                              ),
                            );
                          },
                          child: Column(
                            children: [
                              // Dual tone logo Title
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    "Lets do it ",
                                    style: AppTextStyles.splashTitle.copyWith(
                                      color: AppColors.darkCrimson,
                                    ),
                                  ),
                                  Text(
                                    "keralam",
                                    style: AppTextStyles.splashTitle.copyWith(
                                      color: AppColors.bloodRed,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              // Subtitle Tagline
                              Text(
                                "EVERY DROP COUNTS",
                                style: AppTextStyles.splashSubtitle,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 60),

                        // Elegant progress indicator at the bottom
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 48.0),
                          child: Column(
                            children: [
                              // Progress value tracker
                              Container(
                                width: double.infinity,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: AppColors.creamAccent,
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Stack(
                                  children: [
                                    LayoutBuilder(
                                      builder: (context, constraints) {
                                        return AnimatedContainer(
                                          duration:
                                              const Duration(milliseconds: 100),
                                          width: constraints.maxWidth *
                                              state.progress,
                                          height: double.infinity,
                                          decoration: BoxDecoration(
                                            gradient: AppColors.bloodGradient,
                                            borderRadius:
                                                BorderRadius.circular(10),
                                            boxShadow: [
                                              BoxShadow(
                                                color: AppColors.bloodRed
                                                    .withOpacity(0.3),
                                                blurRadius: 4,
                                                offset: const Offset(0, 1),
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 32),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildDecorativeBubble(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

// Custom Painter to draw a 3D-Glossy Blood Drop shape
class BloodDropPainter extends CustomPainter {
  final Color color;

  BloodDropPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(size.width / 2, 0);

    path.cubicTo(
      size.width * 0.78,
      size.height * 0.45,
      size.width,
      size.height * 0.70,
      size.width * 0.5,
      size.height,
    );

    path.cubicTo(
      0.0,
      size.height * 0.70,
      size.width * 0.22,
      size.height * 0.45,
      size.width / 2,
      0.0,
    );

    canvas.drawPath(path, paint);

    final highlightPaint = Paint()
      ..color = Colors.white.withOpacity(0.3)
      ..style = PaintingStyle.fill;

    final highlightPath = Path();
    highlightPath.moveTo(size.width * 0.32, size.height * 0.35);
    highlightPath.cubicTo(
      size.width * 0.24,
      size.height * 0.48,
      size.width * 0.24,
      size.height * 0.65,
      size.width * 0.38,
      size.height * 0.76,
    );
    highlightPath.cubicTo(
      size.width * 0.32,
      size.height * 0.68,
      size.width * 0.28,
      size.height * 0.52,
      size.width * 0.32,
      size.height * 0.35,
    );

    canvas.drawPath(highlightPath, highlightPaint);

    final dotPaint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(
      Offset(size.width * 0.68, size.height * 0.42),
      size.width * 0.05,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant BloodDropPainter oldDelegate) =>
      oldDelegate.color != color;
}
