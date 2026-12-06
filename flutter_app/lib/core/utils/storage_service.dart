// Persistent storage for auth token and current user (SharedPreferences).
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

class StorageService {
  StorageService._();
  static final StorageService instance = StorageService._();

  SharedPreferences? _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  SharedPreferences get _p => _prefs!;

  // ---------- Token ----------
  Future<void> saveToken(String token) async {
    await _p.setString(AppConstants.tokenKey, token);
  }

  String? getToken() => _p.getString(AppConstants.tokenKey);

  Future<void> deleteToken() async => await _p.remove(AppConstants.tokenKey);

  // ---------- User (JSON) ----------
  Future<void> saveUser(Map<String, dynamic> user) async {
    await _p.setString(AppConstants.userKey, jsonEncode(user));
  }

  Map<String, dynamic>? getUser() {
    final raw = _p.getString(AppConstants.userKey);
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }

  Future<void> deleteUser() async => await _p.remove(AppConstants.userKey);

  /// Clear all auth data (logout).
  Future<void> clear() async {
    await deleteToken();
    await deleteUser();
  }

  bool get isLoggedIn => getToken() != null;
}
