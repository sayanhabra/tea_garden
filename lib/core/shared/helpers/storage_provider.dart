import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum StorageKey {
  authToken(value: "AUTH_TOKEN");

  const StorageKey({required this.value});

  final String value;
}

/// This provider stores the auth_token (jwt_token).
final storageProvider =
    StateNotifierProvider<StorageNotifier, Future<String?>>((ref) {
  return StorageNotifier();
});

class StorageNotifier extends StateNotifier<Future<String?>> {
  StorageNotifier() : super(Future.value(null));

  Future<T?> get<T>(StorageKey key) async {
    return (await SharedPreferences.getInstance()).get(key.value) as T?;
  }

  Future<void> setString(StorageKey key, String? value) async {
    (await SharedPreferences.getInstance()).setString(key.value, value ?? "");
  }

  Future<void> setDouble(StorageKey key, double? value) async {
    (await SharedPreferences.getInstance()).setDouble(key.value, value ?? 0);
  }

  Future<void> clear(StorageKey key) async {
    (await SharedPreferences.getInstance()).remove(key.value);
  }
}
