import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/dashboard/data/models/dashboard_snapshot_model.dart';

/// Persists the last valid [DashboardSnapshotModel] and auth session for offline resilience.
class LocalCache {
  LocalCache([this._prefs]);

  static const String _dashboardSnapshotKey = 'cached_dashboard_snapshot_v1';
  static const String _authSessionKey = 'cached_auth_session_v1';
  static const String _rememberEmailKey = 'remembered_login_email_v1';

  final SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ?? await SharedPreferences.getInstance();
  }

  /// Stores [snapshot] as JSON in local storage.
  Future<void> saveDashboardSnapshot(DashboardSnapshotModel snapshot) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(snapshot.toJson());
    await prefs.setString(_dashboardSnapshotKey, encoded);
  }

  /// Loads the cached [DashboardSnapshotModel] marked with `fromCache: true`.
  Future<DashboardSnapshotModel?> loadDashboardSnapshot() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_dashboardSnapshotKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map) {
        return null;
      }
      final snapshot = DashboardSnapshotModel.fromJson(
        Map<String, dynamic>.from(decoded),
      );
      return snapshot.copyWith(fromCache: true);
    } catch (_) {
      return null;
    }
  }

  /// Clears the cached dashboard snapshot.
  Future<void> clearDashboardSnapshot() async {
    final prefs = await _getPrefs();
    await prefs.remove(_dashboardSnapshotKey);
  }

  Future<void> saveAuthSessionJson(Map<String, dynamic> sessionJson) async {
    final prefs = await _getPrefs();
    await prefs.setString(_authSessionKey, jsonEncode(sessionJson));
  }

  Future<Map<String, dynamic>?> loadAuthSessionJson() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(_authSessionKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
    } catch (_) {}
    return null;
  }

  Future<void> clearAuthSession() async {
    final prefs = await _getPrefs();
    await prefs.remove(_authSessionKey);
  }

  Future<void> saveRememberedEmail(String? email) async {
    final prefs = await _getPrefs();
    if (email == null || email.trim().isEmpty) {
      await prefs.remove(_rememberEmailKey);
    } else {
      await prefs.setString(_rememberEmailKey, email.trim().toLowerCase());
    }
  }

  Future<String?> loadRememberedEmail() async {
    final prefs = await _getPrefs();
    return prefs.getString(_rememberEmailKey);
  }
}

final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);

final localCacheProvider = Provider<LocalCache>((ref) {
  return LocalCache(ref.watch(sharedPreferencesProvider));
});
