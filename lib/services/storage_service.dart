import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/site_report.dart';
import '../models/user.dart';

class StorageService {
  static const String _roleKey = 'selected_role';
  static const String _sessionExpiryKey = 'session_expires_at';
  static const String _rememberMeKey = 'remember_me';
  static const String _siteReportsKey = 'site_reports';

  const StorageService();

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();

  Future<void> saveSession(UserRole role, {required bool rememberMe}) async {
    final prefs = await SharedPreferences.getInstance();
    final expiresAt = DateTime.now().add(const Duration(hours: 8)).toUtc();

    await _secureStorage.write(key: _roleKey, value: role.name);
    await _secureStorage.write(
      key: _sessionExpiryKey,
      value: expiresAt.toIso8601String(),
    );
    await prefs.setBool(_rememberMeKey, rememberMe);
  }

  Future<UserRole?> getRole() async {
    final roleName = await _secureStorage.read(key: _roleKey);

    if (roleName == null || roleName.isEmpty) {
      return null;
    }

    for (final role in UserRole.values) {
      if (role.name == roleName) {
        return role;
      }
    }

    return null;
  }

  Future<bool> isSessionValid() async {
    final expiryRaw = await _secureStorage.read(key: _sessionExpiryKey);

    if (expiryRaw == null || expiryRaw.isEmpty) {
      return false;
    }

    final expiry = DateTime.tryParse(expiryRaw);

    if (expiry == null) {
      await clearSession();
      return false;
    }

    final isStillValid = DateTime.now().isBefore(expiry);

    if (!isStillValid) {
      await clearSession();
    }

    return isStillValid;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();

    await _secureStorage.delete(key: _roleKey);
    await _secureStorage.delete(key: _sessionExpiryKey);
    await prefs.remove(_rememberMeKey);
  }

  Future<void> saveRole(UserRole role) async {
    await saveSession(role, rememberMe: true);
  }

  Future<void> clearRole() async {
    await clearSession();
  }

  Future<List<SiteReport>> getSiteReports() async {
    final prefs = await SharedPreferences.getInstance();
    final savedReports = prefs.getString(_siteReportsKey);

    if (savedReports == null || savedReports.isEmpty) {
      return const [];
    }

    final decoded = jsonDecode(savedReports) as List<dynamic>;
    return decoded
        .map(
          (report) => SiteReport.fromJson(
            Map<String, Object?>.from(report as Map),
          ),
        )
        .toList(growable: false);
  }

  Future<void> saveSiteReports(List<SiteReport> reports) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _siteReportsKey,
      jsonEncode(reports.map((report) => report.toJson()).toList()),
    );
  }
}