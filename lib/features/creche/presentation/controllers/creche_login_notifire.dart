// lib/features/creche/presentation/controllers/login_notifier.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tea_garden_project/core/network/auth_token_provider.dart';
import 'package:tea_garden_project/features/creche/domain/models/creche_login_response_model.dart';
import 'package:tea_garden_project/features/creche/domain/repositories/creche_repository.dart';
import 'package:tea_garden_project/features/creche/domain/models/creche_login_request_model.dart';

final crecheLoginProvider =
    StateNotifierProvider<CrecheLoginNotifier, CrecheLoginState>((ref) {
  return CrecheLoginNotifier(ref: ref);
});

class CrecheLoginState {
  final String username;
  final String password;
  final bool isLoading;
  final bool obscurePassword;
  final String? errorMessage;
  final bool isLoggedIn;
  final CrecheLoginResponseModel? userResponse;

  const CrecheLoginState({
    this.username = '',
    this.password = '',
    this.isLoading = false,
    this.obscurePassword = true,
    this.errorMessage,
    this.isLoggedIn = false,
    this.userResponse,
  });

  CrecheLoginState copyWith({
    String? username,
    String? password,
    bool? isLoading,
    bool? obscurePassword,
    String? errorMessage,
    bool? isLoggedIn,
    CrecheLoginResponseModel? userResponse,
  }) {
    return CrecheLoginState(
      username: username ?? this.username,
      password: password ?? this.password,
      isLoading: isLoading ?? this.isLoading,
      obscurePassword: obscurePassword ?? this.obscurePassword,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoggedIn: isLoggedIn ?? this.isLoggedIn,
      userResponse: userResponse ?? this.userResponse,
    );
  }

  bool get isValid => username.trim().isNotEmpty && password.trim().isNotEmpty;

  CrecheLoginState resetForm() {
    return copyWith(
      username: '',
      password: '',
      errorMessage: null,
      isLoading: false,
    );
  }
}

// lib/features/creche/presentation/controllers/creche_login_notifire.dart

class CrecheLoginNotifier extends StateNotifier<CrecheLoginState> {
  final Ref ref;

  CrecheLoginNotifier({required this.ref}) : super(const CrecheLoginState());

  void updateUsername(String value) {
    // Don't check mounted here - it's fine to update state
    state = state.copyWith(username: value, errorMessage: null);
  }

  void updatePassword(String value) {
    state = state.copyWith(password: value, errorMessage: null);
  }

  void togglePasswordVisibility() {
    state = state.copyWith(obscurePassword: !state.obscurePassword);
  }

  Future<void> login(BuildContext context) async {
    if (!state.isValid) {
      state =
          state.copyWith(errorMessage: 'Please enter username and password');
      return;
    }

    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final request = CrecheLoginRequestModel(
        username: state.username.trim(),
        password: state.password.trim(),
      );

      final result =
          await ref.read(crecheAuthRepositoryProvider).crecheLogin(request);

      result.fold(
        (failure) {
          state = state.copyWith(
            isLoading: false,
            errorMessage: failure.error ?? 'Login failed. Please try again.',
          );
        },
        (loginResponse) async {
          if (loginResponse.role == 'attendant') {
            //  }
            await ref.read(authTokenProvider.notifier).setTokens(
                  loginResponse.access,
                  // loginResponse.refresh,
                );

            if (loginResponse.access != null) {
              await refreshToken();
            }

            // Reset state after successful login
            state = state.copyWith(
              isLoading: false,
              isLoggedIn: true,
              userResponse: loginResponse,
            );

            // Navigate after state update using a post-frame callback
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (context.mounted) {
                context.go('/creche');
              }
            });
          } else {
            state = state.copyWith(
              isLoading: false,
              errorMessage: 'Unauthorized role. Access denied.',
            );
          }
        },
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'An unexpected error occurred. Please try again.',
      );
    }
  }

  Future<void> refreshToken() async {
    try {
      final result =
          await ref.read(crecheAuthRepositoryProvider).refreshToken();

      result.fold(
        (failure) {
          debugPrint('Token refresh failed: ${failure.error}');
        },
        (tokenData) async {
          final accessToken = tokenData['access'] as String;
          await ref
              .read(authTokenProvider.notifier)
              .updateAccessToken(accessToken);
          debugPrint('Token refreshed successfully');
        },
      );
    } catch (e) {
      debugPrint('Failed to refresh token: $e');
    }
  }

  void clearError() {
    state = state.copyWith(errorMessage: null);
  }

  void clearForm() {
    state = state.resetForm();
  }
}
