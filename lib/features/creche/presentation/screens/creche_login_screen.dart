// lib/features/creche/presentation/screens/creche_login_screen.dart

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/core/shared/widgets/custom_button.dart';
import 'package:tea_garden_project/core/shared/widgets/custom_form_fields.dart';
import 'package:tea_garden_project/features/creche/presentation/controllers/creche_login_notifire.dart';

class CrecheLoginScreen extends ConsumerStatefulWidget {
  const CrecheLoginScreen({super.key});

  @override
  ConsumerState<CrecheLoginScreen> createState() => _CrecheLoginScreenState();
}

class _CrecheLoginScreenState extends ConsumerState<CrecheLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _hasValidated = false;

  @override
  Widget build(BuildContext context) {
    final loginState = ref.watch(crecheLoginProvider);
    final loginNotifier = ref.read(crecheLoginProvider.notifier);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const IconTheme(
            data: IconThemeData(color: Colors.white),
            child: BackButtonIcon(),
          ),
        ),
      ),
      // backgroundColor: Colors.white,
      body: Stack(fit: StackFit.expand, children: <Widget>[
        // Blurred background (same asset as landing)
        Positioned.fill(
          child: ImageFiltered(
            imageFilter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Image.asset(
              'assets/images/landing_bg.png',
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                const Color(0xFF0F172A).withValues(alpha: 0.42),
                const Color(0xFF0F172A).withValues(alpha: 0.58),
              ],
            ),
          ),
        ),
        SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              autovalidateMode: _hasValidated
                  ? AutovalidateMode.onUserInteraction
                  : AutovalidateMode.disabled,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 50),

                  // Logo
                  Container(
                    height: 100,
                    width: 100,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Color(0xFF2E7D32), Color(0xFF4CAF50)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.agriculture,
                        size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 24),

                  // Welcome Text
                  const Text(
                    'Welcome Back!',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),

                  // Username Field
                  BuildTextField(
                    themeColor: Colors.white,
                    label: 'Username',
                    icon: Icons.person_outline,
                    hint: 'Enter your username',
                    initialValue: loginState.username,
                    onChanged: loginNotifier.updateUsername,
                    isRequired: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter username';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // Password Field
                  BuildTextField(
                    themeColor: Colors.white,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    hint: 'Enter your password',
                    obscureText: loginState.obscurePassword,
                    initialValue: loginState.password,
                    onChanged: loginNotifier.updatePassword,
                    isRequired: true,
                    suffixIcon: IconButton(
                      icon: Icon(
                        loginState.obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        color: Colors.grey[400],
                      ),
                      onPressed: loginNotifier.togglePasswordVisibility,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please enter password';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 6),

                  // Forgot Password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {},
                      child: const Text(
                        'Forgot Password?',
                        style: TextStyle(
                            decoration: TextDecoration.underline,
                            color: Colors.white,
                            fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Error Message
                  if (loginState.errorMessage != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.error_outline,
                              color: Colors.red[700], size: 20),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              loginState.errorMessage!,
                              style: TextStyle(color: Colors.red[700]),
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Login Button
                  CustomButton(
                    text: 'Login',
                    onPressed: () {
                      // Validate after first press
                      if (!_hasValidated) {
                        setState(() {
                          _hasValidated = true;
                        });
                      }

                      if (_formKey.currentState?.validate() ?? false) {
                        loginNotifier.login(context);
                      }
                    },
                    isLoading: loginState.isLoading,
                    isEnabled: !loginState.isLoading,
                    backgroundColor: Colors.green[700],
                    textColor: Colors.white,
                    width: double.infinity,
                    height: 56,
                    borderRadius: 16,
                  ),
                  const SizedBox(height: 24),

                  // Sign Up Link
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Don't have an account? ",
                          style: TextStyle(color: Colors.white)),
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, '/registration'),
                        child: const Text('Sign Up',
                            style: TextStyle(
                                decoration: TextDecoration.underline,
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ]),
    );
  }
}
