import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/routing/app_routes.dart';
import '../../../core/session/user_session.dart';
import '../../../core/utils/validators.dart';
import '../controller/auth_controller.dart';
import '../widgets/auth_brand_header.dart';
import '../widgets/auth_glass_panel.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/gradient_auth_button.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final AuthController _authController = AuthController();
  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _studentIdController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController =
      TextEditingController();

  @override
  void dispose() {
    _authController.dispose();
    _fullNameController.dispose();
    _studentIdController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    FocusScope.of(context).unfocus();

    final requiredChecks = <String?>[
      Validators.requiredField(
        _fullNameController.text,
        fieldName: 'Full name',
      ),
      Validators.requiredField(
        _studentIdController.text,
        fieldName: 'Student ID',
      ),
      Validators.email(_emailController.text),
      Validators.requiredField(_passwordController.text, fieldName: 'Password'),
    ];

    for (final error in requiredChecks) {
      if (error != null) {
        _showMessage(error);
        return;
      }
    }

    if (_passwordController.text.length < 6) {
      _showMessage('Password must contain at least 6 characters.');
      return;
    }

    if (_passwordController.text != _confirmPasswordController.text) {
      _showMessage('The password confirmation does not match.');
      return;
    }

    final success = await _authController.register(
      fullName: _fullNameController.text,
      studentId: _studentIdController.text,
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

    _showMessage(_authController.errorMessage ?? 'Account creation failed.');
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
                  final panelHeight = (constraints.maxHeight * 0.78).clamp(
                    570.0,
                    700.0,
                  );

                  return Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      Image.asset(
                        AppAssets.loginBackground,
                        fit: BoxFit.cover,
                        alignment: Alignment.topCenter,
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: IconButton.filledTonal(
                          onPressed: () => Navigator.of(context).pop(),
                          icon: const Icon(Icons.arrow_back),
                        ),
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
                            borderRadius: 44,
                            child: SingleChildScrollView(
                              padding: const EdgeInsets.fromLTRB(
                                28,
                                18,
                                28,
                                28,
                              ),
                              child: Column(
                                children: <Widget>[
                                  const AuthBrandHeader(compact: true),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Create your library account',
                                    style: TextStyle(
                                      fontFamily: 'Raleway',
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF575B54),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  AuthTextField(
                                    controller: _fullNameController,
                                    hintText: 'Full name',
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const <String>[
                                      AutofillHints.name,
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  AuthTextField(
                                    controller: _studentIdController,
                                    hintText: 'Student ID',
                                    textInputAction: TextInputAction.next,
                                  ),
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
                                  const SizedBox(height: 10),
                                  AuthTextField(
                                    controller: _passwordController,
                                    hintText: 'Password',
                                    obscureText: true,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const <String>[
                                      AutofillHints.newPassword,
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  AuthTextField(
                                    controller: _confirmPasswordController,
                                    hintText: 'Confirm password',
                                    obscureText: true,
                                    textInputAction: TextInputAction.done,
                                    onSubmitted: (_) => _register(),
                                  ),
                                  const SizedBox(height: 18),
                                  GradientAuthButton(
                                    label: 'Create Account',
                                    isLoading: _authController.isLoading,
                                    onPressed: _register,
                                  ),
                                  const SizedBox(height: 12),
                                  TextButton(
                                    onPressed: _authController.isLoading
                                        ? null
                                        : () => Navigator.of(context).pop(),
                                    child: const Text(
                                      'Already have an account? Sign In',
                                      style: TextStyle(
                                        fontFamily: 'Roboto',
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF3B0071),
                                      ),
                                    ),
                                  ),
                                ],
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
