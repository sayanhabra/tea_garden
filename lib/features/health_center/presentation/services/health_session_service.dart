import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class HealthSessionService {
  HealthSessionService._();

  static const String doctorRole = 'doctor';
  static const String nurseRole = 'nurse';
  static const String adminRole = 'admin';

  static String _faceKey(String role) => 'health_face_setup_$role';
  static String _loginKey(String role) => 'health_login_ms_$role';
  static String _logoutKey(String role) => 'health_logout_ms_$role';
  static const String _doctorEntryExitKey = 'doctor_entry_exit_records';

  static Future<bool> isFaceSetupDone(String role) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_faceKey(role)) ?? false;
  }

  static Future<void> markFaceSetupDone(String role) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_faceKey(role), true);
  }

  static Future<void> markLogin(String role) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_loginKey(role), DateTime.now().millisecondsSinceEpoch);
  }

  static Future<void> markLogout(String role) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_logoutKey(role), DateTime.now().millisecondsSinceEpoch);
  }

  static Future<DateTime?> getLoginTime(String role) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final int? ms = prefs.getInt(_loginKey(role));
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }

  static Future<bool> canLogout(String role) async {
    final DateTime? loginTime = await getLoginTime(role);
    if (loginTime == null) return false;
    return DateTime.now().difference(loginTime) >= logoutUnlockDuration(role);
  }

  static Duration logoutUnlockDuration(String role) {
    // Temporary demo rule requested by user for doctor flow.
    if (role == doctorRole) return const Duration(minutes: 2);
    return const Duration(hours: 2);
  }

  static Future<void> saveDoctorEntryExitRecords(
    List<Map<String, dynamic>> records,
  ) async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_doctorEntryExitKey, jsonEncode(records));
  }

  static Future<List<Map<String, dynamic>>> getDoctorEntryExitRecords() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_doctorEntryExitKey);
    if (raw == null || raw.isEmpty) return <Map<String, dynamic>>[];
    final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> e) => e)
        .toList();
  }
}
