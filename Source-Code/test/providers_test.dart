import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/constants/bookmark_status.dart';
import 'package:savevia/core/constants/scheme_categories.dart';
import 'package:savevia/data/scheme_repository.dart';
import 'package:savevia/providers/bookmark_provider.dart';
import 'package:savevia/providers/checklist_provider.dart';
import 'package:savevia/providers/search_filter_provider.dart';
import 'package:savevia/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('BookmarkProvider', () {
    test('toggles, updates status/note/pin, and persists across loads', () async {
      final storage = StorageService();
      final provider = BookmarkProvider(storage);
      await provider.load();

      expect(provider.totalCount, 0);
      await provider.toggleBookmark('pmjay-ayushman-health');
      expect(provider.isBookmarked('pmjay-ayushman-health'), isTrue);

      await provider.updateStatus('pmjay-ayushman-health', BookmarkStatus.applied);
      await provider.updateNote('pmjay-ayushman-health', 'Card downloaded');
      await provider.togglePin('pmjay-ayushman-health');

      final reloaded = BookmarkProvider(StorageService());
      await reloaded.load();
      final entry = reloaded.entryFor('pmjay-ayushman-health');
      expect(entry, isNotNull);
      expect(entry!.status, BookmarkStatus.applied);
      expect(entry.personalNote, 'Card downloaded');
      expect(entry.isPinned, isTrue);
    });
  });

  group('ChecklistProvider', () {
    test('tracks universal and per-scheme step completions', () async {
      final provider = ChecklistProvider(StorageService());
      await provider.load();

      final scheme = SchemeRepository.findById('pm-kisan-income')!;
      expect(provider.completedStepsForScheme(scheme), 0);

      await provider.toggleStep(scheme.nextSteps.first.id);
      await provider.toggleUniversalItem(provider.universalItems.first.id);

      expect(provider.completedStepsForScheme(scheme), 1);
      expect(provider.universalCompletedCount, 1);

      await provider.resetSchemeSteps(scheme);
      expect(provider.completedStepsForScheme(scheme), 0);
    });
  });

  group('SearchFilterProvider', () {
    test('updates filters and maintains bounded recent search history', () async {
      final provider = SearchFilterProvider(StorageService());
      await provider.load();

      provider.selectCategoryExplicit(SchemeCategory.agriculture);
      expect(
        provider.filteredSchemes.every((s) => s.category == SchemeCategory.agriculture),
        isTrue,
      );

      await provider.recordSearch('farmer');
      await provider.recordSearch('scholarship');
      expect(provider.recentSearches.first, 'scholarship');

      provider.clearFilters();
      expect(provider.criteria.hasActiveFilters, isFalse);
    });
  });
}
