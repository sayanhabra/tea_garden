// import 'package:flutter_riverpod/flutter_riverpod.dart';

// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:tea_garden_project/core/shared/helpers/storage_provider.dart';

// /// This provider stores the auth_token (jwt_token).
// final authTokenProvider =
//     StateNotifierProvider<AuthTokenNotifier, Future<String?>>((ref) {
//       return AuthTokenNotifier();
//     });

// class AuthTokenNotifier extends StateNotifier<Future<String?>> {
//   AuthTokenNotifier() : super(Future.value(null));

//   /// gets the authToken from secure storage
//   Future<String?> getToken() async {
//     return (await SharedPreferences.getInstance()).getString(
//       StorageKey.authToken.value,
//     );
//   }

//   /// updates the authToken from secure storage
//   Future<void> updateToken(String? authToken) async {
//     print("update token: 'auth_token',$authToken");
//     (await SharedPreferences.getInstance()).setString(
//       StorageKey.authToken.value,
//       authToken ?? "",
//     );
//   }

//   /// clears the authToken from secure storage
//   Future<void> clearToken() async {
//     print("clear token: 'auth_token'");
//     (await SharedPreferences.getInstance()).remove(StorageKey.authToken.value);
//   }
// }

// lib/core/network/auth_token_provider.dart

// lib/core/network/auth_token_provider.dart

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

final authTokenProvider =
    StateNotifierProvider<AuthTokenNotifier, AuthTokenState>((ref) {
  return AuthTokenNotifier();
});

class AuthTokenState {
  final String? accessToken;
  final String? refreshToken;
  final bool isAuthenticated;

  const AuthTokenState({
    this.accessToken,
    this.refreshToken,
    this.isAuthenticated = false,
  });

  AuthTokenState copyWith({
    String? accessToken,
    String? refreshToken,
    bool? isAuthenticated,
  }) {
    return AuthTokenState(
      accessToken: accessToken ?? this.accessToken,
      refreshToken: refreshToken ?? this.refreshToken,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
    );
  }
}

class AuthTokenNotifier extends StateNotifier<AuthTokenState> {
  AuthTokenNotifier() : super(const AuthTokenState()) {
    _loadTokens();
  }

  Future<void> _loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    final accessToken = prefs.getString('access_token');
    final refreshToken = prefs.getString('refresh_token');

    if (accessToken != null) {
      state = state.copyWith(
        accessToken: accessToken,
        refreshToken: refreshToken,
        isAuthenticated: true,
      );
    }
  }

  Future<void> setTokens(String accessToken, [String? refreshToken]) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', accessToken);

    if (refreshToken != null) {
      await prefs.setString('refresh_token', refreshToken);
    }

    state = state.copyWith(
      accessToken: accessToken,
      refreshToken: refreshToken,
      isAuthenticated: true,
    );
  }

  Future<void> updateAccessToken(String newAccessToken) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_token', newAccessToken);

    state = state.copyWith(
      accessToken: newAccessToken,
      isAuthenticated: true,
    );
  }

  Future<void> clearTokens() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_token');
    await prefs.remove('refresh_token');

    state = const AuthTokenState();
  }

  String? getToken() => state.accessToken;
}
