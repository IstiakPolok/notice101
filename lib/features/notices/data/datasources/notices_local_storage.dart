import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

const _readOverridesKey = 'notices_read_overrides_v1';

/// Persists per-notice read overrides (`{id: isRead}`) so both mark-read and
/// swipe-to-unread choices survive an app restart.
class NoticesLocalStorage {
  NoticesLocalStorage(this._prefs);

  final SharedPreferences _prefs;

  Map<String, bool> loadReadOverrides() {
    final raw = _prefs.getString(_readOverridesKey);
    if (raw == null || raw.isEmpty) return {};

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      return decoded.map((key, value) => MapEntry(key, value == true));
    } catch (_) {
      return {};
    }
  }

  Future<void> setReadStatus(String id, bool isRead) async {
    final overrides = loadReadOverrides()..[id] = isRead;
    await _prefs.setString(_readOverridesKey, jsonEncode(overrides));
  }

  Future<void> markAllAsRead(Iterable<String> ids) async {
    final overrides = loadReadOverrides();
    for (final id in ids) {
      overrides[id] = true;
    }
    await _prefs.setString(_readOverridesKey, jsonEncode(overrides));
  }

  Future<void> clear() async {
    await _prefs.remove(_readOverridesKey);
  }
}
