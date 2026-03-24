import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class AppPreferences {
  static const _keyToken = 'token';
  static const _keyHasSeenOnboarding = 'has_seen_onboarding';
  static const _keyUser = 'user';

  final SharedPreferences prefs;

  AppPreferences(this.prefs);

  Future<void> saveToken(String token) async {
    await prefs.setString(_keyToken, token);
  }

  String? getToken() {
    return prefs.getString(_keyToken);
  }

  bool hasSeenOnboarding() {
    return prefs.getBool(_keyHasSeenOnboarding) ?? false;
  }

  Future<void> setHasSeenOnboarding(bool value) async {
    await prefs.setBool(_keyHasSeenOnboarding, value);
  }

  Future<void> saveUserData({
    required String id,
    required String email,
    String? fullName,
    String? phone,
  }) async {
    final data = <String, dynamic>{
      'id': id,
      'email': email,
      'fullName': fullName,
      'phone': phone,
    };
    await prefs.setString(_keyUser, jsonEncode(data));
  }

  Map<String, dynamic>? getUserData() {
    final raw = prefs.getString(_keyUser);
    if (raw == null) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<void> clearUserData() async {
    await prefs.remove(_keyUser);
  }
}
