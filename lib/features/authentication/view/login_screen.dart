import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/utils/validators.dart';
import '../../../core/session/user_session.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_brand_header.dart';
import '../widgets/auth_glass_panel.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/gradient_auth_button.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final AuthController _authController = AuthController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _authController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    FocusScope.of(context).unfocus();

    final emailError = Validators.email(_emailController.text);
    if (emailError != null) {
      _showMessage(emailError);
      return;
    }

    final passwordError = Validators.requiredField(
      _passwordController.text,
      fieldName: 'Password',
    );
    if (passwordError != null) {
      _showMessage(passwordError);
      return;
    }

    final success = await _authController.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      final user = _authController.currentUser;

      if (user != null) {
        UserSession.instance.setUser(user);
      }

      Navigator.of(
        context,
      ).pushNamedAndRemoveUntil(AppRoutes.explore, (route) => false);
      return;
    }

    _showMessage(
      _authController.errorMessage ?? 'Sign in failed. Please try again.',
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.dark,
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: Colors.white,
        body: SafeArea(
          bottom: false,
          child: AnimatedBuilder(
            animation: _authController,
            builder: (context, _) {
              final mediaQuery = MediaQuery.of(context);

              return LayoutBuilder(
                builder: (context, constraints) {
                  final panelHeight = (constraints.maxHeight * 0.51).clamp(
                    365.0,
                    430.0,
                  );

                  return Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Image.asset(
                        AppAssets.loginBackground,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                      AnimatedPadding(
                        duration: const Duration(milliseconds: 180),
                        curve: Curves.easeOut,
                        padding: EdgeInsets.only(
                          bottom: mediaQuery.viewInsets.bottom,
                        ),
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: AuthGlassPanel(
                            height: panelHeight,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                28,
                                12,
                                28,
                                22,
                              ),
                              child: AutofillGroup(
                                child: Column(
                                  children: <Widget>[
                                    const AuthBrandHeader(),
                                    const SizedBox(height: 10),
                                    AuthTextField(
                                      controller: _emailController,
                                      hintText: 'Email',
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const <String>[
                                        AutofillHints.email,
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    AuthTextField(
                                      controller: _passwordController,
                                      hintText: 'Password',
                                      obscureText: true,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const <String>[
                                        AutofillHints.password,
                                      ],
                                      onSubmitted: (_) => _signIn(),
                                    ),
                                    const SizedBox(height: 6),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton(
                                        onPressed: () {
                                          _showMessage(
                                            'Password recovery will be added after login is connected.',
                                          );
                                        },
                                        style: TextButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 20,
                                            vertical: 4,
                                          ),
                                          minimumSize: Size.zero,
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          foregroundColor: const Color(
                                            0xFF3B0071,
                                          ),
                                        ),
                                        child: const Text(
                                          'Forgot password?',
                                          style: TextStyle(
                                            fontFamily: 'Roboto',
                                            fontSize: 16,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    GradientAuthButton(
                                      label: 'Sign In',
                                      isLoading: _authController.isLoading,
                                      onPressed: _signIn,
                                    ),
                                    const SizedBox(height: 12),
                                    SizedBox(
                                      width: double.infinity,
                                      height: 48,
                                      child: OutlinedButton(
                                        onPressed: _authController.isLoading
                                            ? null
                                            : () {
                                                Navigator.of(
                                                  context,
                                                ).pushNamed(AppRoutes.signUp);
                                              },
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: Colors.white
                                              .withValues(alpha: 0.92),
                                          foregroundColor: const Color(
                                            0xFF1C370A,
                                          ),
                                          side: const BorderSide(
                                            color: Color(0xFF6D736B),
                                            width: 1.35,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              28,
                                            ),
                                          ),
                                        ),
                                        child: const Text(
                                          'Sign Up',
                                          style: TextStyle(
                                            fontFamily: 'Raleway',
                                            fontSize: 22,
                                            fontWeight: FontWeight.w800,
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
                    ],
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
