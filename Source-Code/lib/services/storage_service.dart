import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/bookmark_entry.dart';

/// Persists Savevia user bookmarks, checklist progress, and recent searches locally.
class StorageService {
  StorageService([this._prefs]);

  static const String _bookmarksKey = 'savevia_bookmarks_v1';
  static const String _completedStepsKey = 'savevia_completed_steps_v1';
  static const String _universalStepsKey = 'savevia_universal_steps_v1';
  static const String _recentSearchesKey = 'savevia_recent_searches_v1';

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
}
