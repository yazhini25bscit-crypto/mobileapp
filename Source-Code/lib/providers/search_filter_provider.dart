import 'package:material_ui/material_ui.dart';

import '../core/constants/scheme_categories.dart';
import '../data/scheme_repository.dart';
import '../models/scheme.dart';
import '../services/scheme_search_service.dart';
import '../services/storage_service.dart';

/// Manages search query state, active filters, and recent search terms.
class SearchFilterProvider extends ChangeNotifier {
  SearchFilterProvider(this._storage);

  final StorageService _storage;
  SchemeFilterCriteria _criteria = const SchemeFilterCriteria();
  final List<String> _recentSearches = [];

  SchemeFilterCriteria get criteria => _criteria;
  List<String> get recentSearches => List<String>.unmodifiable(_recentSearches);

  List<Scheme> get filteredSchemes =>
      SchemeSearchService.search(SchemeRepository.allSchemes, _criteria);

  Future<void> load() async {
    final loaded = await _storage.loadRecentSearches();
    _recentSearches
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  void setQuery(String query) {
    _criteria = _criteria.copyWith(query: query);
    notifyListeners();
  }

  void setCategory(SchemeCategory? category) {
    final next = _criteria.category == category ? null : category;
    _criteria = _criteria.copyWith(category: () => next);
    notifyListeners();
  }

  void selectCategoryExplicit(SchemeCategory? category) {
    _criteria = _criteria.copyWith(category: () => category);
    notifyListeners();
  }

  void setChannel(ApplicationChannel? channel) {
    final next = _criteria.channel == channel ? null : channel;
    _criteria = _criteria.copyWith(channel: () => next);
    notifyListeners();
  }

  void setTargetGroup(String? targetGroup) {
    final next = _criteria.targetGroup == targetGroup ? null : targetGroup;
    _criteria = _criteria.copyWith(targetGroup: () => next);
    notifyListeners();
  }

  void clearFilters() {
    _criteria = const SchemeFilterCriteria();
    notifyListeners();
  }

  Future<void> recordSearch(String rawQuery) async {
    final trimmed = rawQuery.trim();
    if (trimmed.length < 2) return;
    _recentSearches.removeWhere((q) => q.toLowerCase() == trimmed.toLowerCase());
    _recentSearches.insert(0, trimmed);
    if (_recentSearches.length > 6) {
      _recentSearches.removeRange(6, _recentSearches.length);
    }
    notifyListeners();
    await _storage.saveRecentSearches(_recentSearches);
  }

  Future<void> removeRecentSearch(String query) async {
    _recentSearches.remove(query);
    notifyListeners();
    await _storage.saveRecentSearches(_recentSearches);
  }
}
