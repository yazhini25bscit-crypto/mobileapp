import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/bookmark_entry.dart';

/// Persists Savevia user bookmarks, checklist progress, language, onboarding, and notification settings.
class StorageService {
  StorageService([this._prefs]);

  static const String _bookmarksKey = 'savevia_bookmarks_v1';
  static const String _completedStepsKey = 'savevia_completed_steps_v1';
  static const String _universalStepsKey = 'savevia_universal_steps_v1';
  static const String _recentSearchesKey = 'savevia_recent_searches_v1';
  static const String _languageCodeKey = 'savevia_language_v1';
  static const String _onboardingDoneKey = 'savevia_onboarding_done_v1';
  static const String _currentUserIdKey = 'savevia_current_user_id_v1';
  static const String _notifPrefsKey = 'savevia_notif_prefs_v1';

  SharedPreferences? _prefs;

  Future<SharedPreferences> _instance() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<BookmarkEntry>> loadBookmarks() async {
    final prefs = await _instance();
    final raw = prefs.getString(_bookmarksKey);
    if (raw == null || raw.isEmpty) return const [];
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(BookmarkEntry.fromJson)
          .toList();
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveBookmarks(List<BookmarkEntry> entries) async {
    final prefs = await _instance();
    final payload = jsonEncode(entries.map((e) => e.toJson()).toList());
    await prefs.setString(_bookmarksKey, payload);
  }

  Future<Set<String>> loadCompletedSteps() async {
    final prefs = await _instance();
    return (prefs.getStringList(_completedStepsKey) ?? const []).toSet();
  }

  Future<void> saveCompletedSteps(Set<String> stepIds) async {
    final prefs = await _instance();
    await prefs.setStringList(_completedStepsKey, stepIds.toList()..sort());
  }

  Future<Set<String>> loadUniversalSteps() async {
    final prefs = await _instance();
    return (prefs.getStringList(_universalStepsKey) ?? const []).toSet();
  }

  Future<void> saveUniversalSteps(Set<String> stepIds) async {
    final prefs = await _instance();
    await prefs.setStringList(_universalStepsKey, stepIds.toList()..sort());
  }

  Future<List<String>> loadRecentSearches() async {
    final prefs = await _instance();
    return prefs.getStringList(_recentSearchesKey) ?? const [];
  }

  Future<void> saveRecentSearches(List<String> queries) async {
    final prefs = await _instance();
    await prefs.setStringList(_recentSearchesKey, queries);
  }

  Future<String> loadLanguageCode() async {
    final prefs = await _instance();
    return prefs.getString(_languageCodeKey) ?? 'en';
  }

  Future<void> saveLanguageCode(String code) async {
    final prefs = await _instance();
    await prefs.setString(_languageCodeKey, code);
  }

  Future<bool> loadOnboardingDone() async {
    final prefs = await _instance();
    return prefs.getBool(_onboardingDoneKey) ?? false;
  }

  Future<void> saveOnboardingDone(bool done) async {
    final prefs = await _instance();
    await prefs.setBool(_onboardingDoneKey, done);
  }

  Future<String?> loadCurrentUserId() async {
    final prefs = await _instance();
    return prefs.getString(_currentUserIdKey);
  }

  Future<void> saveCurrentUserId(String? userId) async {
    final prefs = await _instance();
    if (userId == null) {
      await prefs.remove(_currentUserIdKey);
    } else {
      await prefs.setString(_currentUserIdKey, userId);
    }
  }

  Future<Map<String, bool>> loadNotificationPrefs() async {
    final prefs = await _instance();
    final raw = prefs.getString(_notifPrefsKey);
    if (raw == null || raw.isEmpty) {
      return {
        'reminders': true,
        'updates': true,
        'pendingDocs': true,
        'deadlines': true,
      };
    }
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return decoded.map((k, v) => MapEntry(k, v == true));
    } catch (_) {
      return {
        'reminders': true,
        'updates': true,
        'pendingDocs': true,
        'deadlines': true,
      };
    }
  }

  Future<void> saveNotificationPrefs(Map<String, bool> prefsMap) async {
    final prefs = await _instance();
    await prefs.setString(_notifPrefsKey, jsonEncode(prefsMap));
  }
}
