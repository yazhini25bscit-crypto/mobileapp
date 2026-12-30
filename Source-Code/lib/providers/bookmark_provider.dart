import 'package:material_ui/material_ui.dart';

import '../core/constants/bookmark_status.dart';
import '../models/bookmark_entry.dart';
import '../services/storage_service.dart';

/// Manages user-bookmarked schemes, workflow statuses, pins, and personal notes.
class BookmarkProvider extends ChangeNotifier {
  BookmarkProvider(this._storage);

  final StorageService _storage;
  final Map<String, BookmarkEntry> _bookmarks = {};
  bool _loaded = false;

  bool get isLoaded => _loaded;
  int get totalCount => _bookmarks.length;

  List<BookmarkEntry> get allBookmarks {
    final list = _bookmarks.values.toList();
    list.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.savedAt.compareTo(a.savedAt);
    });
    return list;
  }

  bool isBookmarked(String schemeId) => _bookmarks.containsKey(schemeId);

  BookmarkEntry? entryFor(String schemeId) => _bookmarks[schemeId];

  int countByStatus(BookmarkStatus status) {
    return _bookmarks.values.where((e) => e.status == status).length;
  }

  List<BookmarkEntry> filterByStatus(BookmarkStatus? status) {
    final base = allBookmarks;
    if (status == null) return base;
    return base.where((e) => e.status == status).toList();
  }

  Future<void> load() async {
    final saved = await _storage.loadBookmarks();
    _bookmarks.clear();
    for (final entry in saved) {
      _bookmarks[entry.schemeId] = entry;
    }
    _loaded = true;
    notifyListeners();
  }

  Future<bool> toggleBookmark(String schemeId) async {
    if (_bookmarks.containsKey(schemeId)) {
      _bookmarks.remove(schemeId);
      notifyListeners();
      await _persist();
      return false;
    }

    _bookmarks[schemeId] = BookmarkEntry(
      schemeId: schemeId,
      status: BookmarkStatus.shortlisted,
      savedAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
    return true;
  }

  Future<void> updateStatus(String schemeId, BookmarkStatus status) async {
    final existing = _bookmarks[schemeId];
    if (existing == null) {
      _bookmarks[schemeId] = BookmarkEntry(
        schemeId: schemeId,
        status: status,
        savedAt: DateTime.now(),
      );
    } else {
      _bookmarks[schemeId] = existing.copyWith(status: status);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> updateNote(String schemeId, String note) async {
    final existing = _bookmarks[schemeId];
    if (existing == null) {
      _bookmarks[schemeId] = BookmarkEntry(
        schemeId: schemeId,
        status: BookmarkStatus.shortlisted,
        savedAt: DateTime.now(),
        personalNote: note.trim(),
      );
    } else {
      _bookmarks[schemeId] = existing.copyWith(personalNote: note.trim());
    }
    notifyListeners();
    await _persist();
  }

  Future<void> togglePin(String schemeId) async {
    final existing = _bookmarks[schemeId];
    if (existing == null) return;
    _bookmarks[schemeId] = existing.copyWith(isPinned: !existing.isPinned);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() => _storage.saveBookmarks(_bookmarks.values.toList());
}
