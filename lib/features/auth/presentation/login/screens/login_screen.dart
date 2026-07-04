import 'package:blood_group/core/constants/colors.dart';
import 'package:blood_group/core/constants/text_styles.dart';
import 'package:blood_group/features/admin/presentation/dashboard/screens/admin_dashboard_screen.dart';
import 'package:blood_group/features/dashboard/presentation/screens/main_dashboard_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../screens/registration_screen.dart';
import '../../widgets/auth_text_field.dart';
import '../../widgets/auth_primary_button.dart';
import '../widgets/login_header.dart';
import '../widgets/forgot_password_link.dart';
import '../widgets/login_register_prompt.dart';
import '../bloc/login_bloc.dart';
import '../bloc/login_event.dart';
import '../bloc/login_state.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _emailFieldKey = GlobalKey<FormFieldState<String>>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeOut));
    _fadeController.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _fadeController.dispose();
    super.dispose();
  }

  void _showForgotPasswordDialog(BuildContext context) {
    if (!(_emailFieldKey.currentState?.validate() ?? false)) {
      return;
    }
    final email = _emailController.text.trim();
    final bloc = context.read<LoginBloc>();

    showDialog(
      context: context,
      builder: (ctx) {
        return BlocProvider.value(
          value: bloc,
          child: BlocConsumer<LoginBloc, LoginState>(
            listener: (context, state) {
              if (state.passwordResetMessage != null) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      state.passwordResetMessage!,
                      style: AppTextStyles.cardBodySelected.copyWith(
                        color: AppColors.creamBackground,
                      ),
                    ),
                    backgroundColor: AppColors.deepBloodRed,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
                context.read<LoginBloc>().add(ClearLoginSuccess());
              }
              if (state.errorMessage != null) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Error: ${state.errorMessage!}',
                      style: AppTextStyles.cardBodySelected.copyWith(
                        color: AppColors.creamBackground,
                      ),
                    ),
                    backgroundColor: AppColors.deepBloodRed,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                );
                context.read<LoginBloc>().add(ClearLoginError());
              }
            },
            builder: (context, state) {
              return AlertDialog(
                backgroundColor: AppColors.creamCard,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  'Reset Password',
                  style: AppTextStyles.cardTitleUnselected.copyWith(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.darkCrimson,
                  ),
                ),
                content: Text(
                  'Send a password reset link to $email?',
                  style: AppTextStyles.cardBodyUnselected.copyWith(
                    color: AppColors.textMedium,
                    fontSize: 15,
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: state.isPasswordResetSending
                        ? null
                        : () => Navigator.of(context).pop(),
                    child: const Text(
                      'CANCEL',
                      style: TextStyle(
                        color: AppColors.textMedium,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.deepBloodRed,
                      foregroundColor: AppColors.creamBackground,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: state.isPasswordResetSending
                        ? null
                        : () {
                            context
                                .read<LoginBloc>()
                                .add(SendPasswordReset(email: email));
                          },
                    child: state.isPasswordResetSending
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(Colors.white),
                            ),
                          )
                        : const Text('SEND'),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _handleLogin(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginBloc>().add(
          SubmitLogin(
            email: _emailController.text.trim(),
            password: _passwordController.text,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => LoginBloc(),
      child: BlocConsumer<LoginBloc, LoginState>(
        listener: (context, state) {
          if (state.errorMessage != null && !state.isPasswordResetSending) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  state.errorMessage!,
                  style: AppTextStyles.cardBodySelected.copyWith(
                    color: AppColors.creamBackground,
                  ),
                ),
                backgroundColor: AppColors.deepBloodRed,
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
            context.read<LoginBloc>().add(ClearLoginError());
          }

          if (state.isSuccess) {
            if (state.isAdmin) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => const AdminDashboardScreen(),
                ),
                (route) => false,
              );
            } else {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (_) => state.donor != null
                      ? MainDashboardScreen(donor: state.donor)
                      : const MainDashboardScreen(),
                ),
                (route) => false,
              );
            }
            context.read<LoginBloc>().add(ClearLoginSuccess());
          }
        },
        builder: (context, state) {
          return Scaffold(
            backgroundColor: AppColors.creamBackground,
            body: AnnotatedRegion<SystemUiOverlayStyle>(
              value: const SystemUiOverlayStyle(
                statusBarColor: Colors.transparent,
                statusBarIconBrightness: Brightness.dark,
                statusBarBrightness: Brightness.light,
              ),
              child: Stack(
                children: [
                  // Decorative background bubble accents
                  Positioned(
                    top: -80,
                    right: -80,
                    child: Container(
                      width: 200,
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.softRose.withOpacity(0.4),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -100,
                    left: -60,
                    child: Container(
                      width: 220,
                      height: 220,
                      decoration: const BoxDecoration(
                        color: AppColors.creamAccent,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),

                  SafeArea(
                    child: Center(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 28.0),
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: Form(
                            key: _formKey,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const SizedBox(height: 20),
                                const LoginHeader(),
                                const SizedBox(height: 40),

                                // Email field using the reusable AuthTextField
                                AuthTextField(
                                  fieldKey: _emailFieldKey,
                                  label: "Email Address",
                                  hint: "e.g. name@example.com",
                                  prefixIcon: Icons.mail_outline_rounded,
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  validator: (value) {
                                    if (value == null || value.trim().isEmpty) {
                                      return "Please enter your email";
                                    }
                                    final emailRegex = RegExp(
                                      r'^[^@]+@[^@]+\.[^@]+$',
                                    );
                                    if (!emailRegex.hasMatch(value.trim())) {
                                      return "Please enter a valid email address";
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Password field using the reusable AuthTextField
                                AuthTextField(
                                  label: "Password",
                                  hint: "••••••••",
                                  prefixIcon: Icons.lock_outline_rounded,
                                  controller: _passwordController,
                                  obscureText: state.obscurePassword,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      state.obscurePassword
                                          ? Icons.visibility_outlined
                                          : Icons.visibility_off_outlined,
                                      color: AppColors.textMedium,
                                    ),
                                    onPressed: () {
                                      context
                                          .read<LoginBloc>()
                                          .add(TogglePasswordVisibility());
                                    },
                                  ),
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return "Please enter your password";
                                    }
                                    if (value.length < 6) {
                                      return "Password must be at least 6 characters";
                                    }
                                    return null;
                                  },
                                ),

                                ForgotPasswordLink(
                                  onTap: () =>
                                      _showForgotPasswordDialog(context),
                                ),
                                const SizedBox(height: 20),

                                // Login button using AuthPrimaryButton
                                AuthPrimaryButton(
                                  label: "LOGIN",
                                  isLoading: state.isLoading,
                                  onPressed: () => _handleLogin(context),
                                ),
                                const SizedBox(height: 28),

                                LoginRegisterPrompt(
                                  onRegisterTap: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const RegistrationScreen(),
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
