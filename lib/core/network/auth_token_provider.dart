import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:tea_garden_project/core/shared/helpers/storage_provider.dart';

/// This provider stores the auth_token (jwt_token).
final authTokenProvider =
    StateNotifierProvider<AuthTokenNotifier, Future<String?>>((ref) {
      return AuthTokenNotifier();
    });

class AuthTokenNotifier extends StateNotifier<Future<String?>> {
  AuthTokenNotifier() : super(Future.value(null));

  /// gets the authToken from secure storage
  Future<String?> getToken() async {
    return (await SharedPreferences.getInstance()).getString(
      StorageKey.authToken.value,
    );
  }

  /// updates the authToken from secure storage
  Future<void> updateToken(String? authToken) async {
    print("update token: 'auth_token',$authToken");
    (await SharedPreferences.getInstance()).setString(
      StorageKey.authToken.value,
      authToken ?? "",
    );
  }

  /// clears the authToken from secure storage
  Future<void> clearToken() async {
    print("clear token: 'auth_token'");
    (await SharedPreferences.getInstance()).remove(StorageKey.authToken.value);
  }
}
