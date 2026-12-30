import 'package:flutter_test/flutter_test.dart';
import 'package:savevia/core/constants/bookmark_status.dart';
import 'package:savevia/core/constants/scheme_categories.dart';
import 'package:savevia/core/l10n/app_strings.dart';
import 'package:savevia/data/scheme_repository.dart';
import 'package:savevia/models/activity_log.dart';
import 'package:savevia/models/app_notification.dart';
import 'package:savevia/providers/activity_provider.dart';
import 'package:savevia/providers/auth_provider.dart';
import 'package:savevia/providers/bookmark_provider.dart';
import 'package:savevia/providers/checklist_provider.dart';
import 'package:savevia/providers/language_provider.dart';
import 'package:savevia/providers/notification_provider.dart';
import 'package:savevia/providers/search_filter_provider.dart';
import 'package:savevia/services/database_service.dart';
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

  group('AuthProvider, LanguageProvider, ActivityProvider & NotificationProvider', () {
    test('registers, validates login, resets password, edits profile, and logs out', () async {
      final db = DatabaseService(useInMemory: true);
      final storage = StorageService();
      final auth = AuthProvider(db, storage);
      await auth.loadSession();

      final regRes = await auth.register(
        fullName: 'Yazhini',
        email: 'yazhini@example.com',
        password: 'password123',
        state: 'Tamil Nadu',
      );
      expect(regRes.success, isTrue);
      expect(auth.isAuthenticated, isTrue);

      await auth.logout();
      expect(auth.isAuthenticated, isFalse);

      final badLogin = await auth.login(
        email: 'yazhini@example.com',
        password: 'wrong',
      );
      expect(badLogin.success, isFalse);

      await auth.resetPassword(
        email: 'yazhini@example.com',
        newPassword: 'newpassword1',
      );
      final goodLogin = await auth.login(
        email: 'yazhini@example.com',
        password: 'newpassword1',
      );
      expect(goodLogin.success, isTrue);

      await auth.updateProfile(
        fullName: 'Yazhini S',
        state: 'Tamil Nadu',
        occupation: 'Student / Youth',
        age: 21,
      );
      expect(auth.currentUser?.fullName, 'Yazhini S');
      expect(auth.currentUser?.age, 21);
    });

    test('persists Tamil language preference, activity history, and notifications', () async {
      final db = DatabaseService(useInMemory: true);
      final storage = StorageService();

      final lang = LanguageProvider(storage);
      await lang.load();
      await lang.setLanguage(AppLanguage.tamil);
      expect(lang.isTamil, isTrue);
      expect(lang.strings.tagline, 'அரசுத் திட்டங்கள் எளிமையாக');

      final activity = ActivityProvider(db);
      await activity.recordSchemeView(SchemeRepository.allSchemes.first);
      await activity.logEvent(
        actionType: ActivityActionType.eligibility,
        title: 'Checked Tamil Nadu eligibility',
      );
      expect(activity.recentlyViewedSchemeIds.length, 1);
      expect(activity.history.length, 2);

      final notifs = NotificationProvider(db, storage);
      await notifs.load();
      final initialCount = notifs.items.length;
      await notifs.triggerNotification(
        title: 'Test Reminder',
        titleTa: 'சோதனை நினைவூட்டல்',
        body: 'Upload Aadhaar PDF',
        bodyTa: 'ஆதார் PDF பதிவேற்றவும்',
        type: NotificationType.reminder,
      );
      expect(notifs.items.length, initialCount + 1);
      await notifs.markAllRead();
      expect(notifs.unreadCount, 0);
    });
  });
}
