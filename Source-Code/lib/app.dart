import 'package:material_ui/material_ui.dart';

import 'core/constants/scheme_categories.dart';
import 'core/theme/app_theme.dart';
import 'data/scheme_repository.dart';
import 'models/scheme.dart';
import 'providers/activity_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/bookmark_provider.dart';
import 'providers/checklist_provider.dart';
import 'providers/language_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/search_filter_provider.dart';
import 'screens/activity_tracker_screen.dart';
import 'screens/auth_screen.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/checklist_activity_screen.dart';
import 'screens/eligibility_matcher_screen.dart';
import 'screens/faq_screen.dart';
import 'screens/guide_home_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/profile_settings_screen.dart';
import 'screens/scheme_comparison_screen.dart';
import 'screens/scheme_detail_screen.dart';
import 'screens/search_schemes_screen.dart';
import 'screens/splash_screen.dart';
import 'services/database_service.dart';
import 'services/storage_service.dart';

/// Root Savevia application coordinating Splash -> Onboarding -> Auth -> Citizen Workspace.
class SaveviaApp extends StatefulWidget {
  const SaveviaApp({
    super.key,
    this.storageService,
    this.databaseService,
    this.showSplash = true,
    this.skipOnboardingAndAuthForTesting = false,
  });

  final StorageService? storageService;
  final DatabaseService? databaseService;
  final bool showSplash;
  final bool skipOnboardingAndAuthForTesting;

  @override
  State<SaveviaApp> createState() => _SaveviaAppState();
}

class _SaveviaAppState extends State<SaveviaApp> {
  late final StorageService _storage;
  late final DatabaseService _db;
  late final LanguageProvider _languageProvider;
  late final AuthProvider _authProvider;
  late final BookmarkProvider _bookmarkProvider;
  late final ChecklistProvider _checklistProvider;
  late final SearchFilterProvider _searchProvider;
  late final ActivityProvider _activityProvider;
  late final NotificationProvider _notificationProvider;

  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  int _selectedIndex = 0;
  late bool _splashDone;

  @override
  void initState() {
    super.initState();
    _splashDone = !widget.showSplash;
    _storage = widget.storageService ?? StorageService();
    _db = widget.databaseService ?? DatabaseService();
    _languageProvider = LanguageProvider(_storage)..load();
    _authProvider = AuthProvider(_db, _storage);
    _bookmarkProvider = BookmarkProvider(_storage)..load();
    _checklistProvider = ChecklistProvider(_storage)..load();
    _searchProvider = SearchFilterProvider(_storage)..load();
    _activityProvider = ActivityProvider(_db)..load();
    _notificationProvider = NotificationProvider(_db, _storage)..load();

    _bootstrap();
  }

  Future<void> _bootstrap() async {
    await _db.seedSchemes(SchemeRepository.allSchemes);
    await _authProvider.loadSession();
    if (widget.skipOnboardingAndAuthForTesting) {
      await _authProvider.completeOnboarding();
      if (!_authProvider.isAuthenticated) {
        await _authProvider.loginAsGuest();
      }
    }
  }

  @override
  void dispose() {
    _languageProvider.dispose();
    _authProvider.dispose();
    _bookmarkProvider.dispose();
    _checklistProvider.dispose();
    _searchProvider.dispose();
    _activityProvider.dispose();
    _notificationProvider.dispose();
    super.dispose();
  }

  void _openSchemeDetail(Scheme scheme) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeDetailScreen(
          scheme: scheme,
          bookmarkProvider: _bookmarkProvider,
          checklistProvider: _checklistProvider,
          languageProvider: _languageProvider,
          activityProvider: _activityProvider,
        ),
      ),
    );
  }

  void _openEligibilityActivity() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => EligibilityMatcherScreen(
          bookmarkProvider: _bookmarkProvider,
          languageProvider: _languageProvider,
          activityProvider: _activityProvider,
          onOpenScheme: _openSchemeDetail,
        ),
      ),
    );
  }

  void _openCompare() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeComparisonScreen(
          languageProvider: _languageProvider,
          activityProvider: _activityProvider,
        ),
      ),
    );
  }

  void _openActivityTracker() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => ActivityTrackerScreen(
          activityProvider: _activityProvider,
          bookmarkProvider: _bookmarkProvider,
          checklistProvider: _checklistProvider,
          languageProvider: _languageProvider,
          onOpenScheme: _openSchemeDetail,
        ),
      ),
    );
  }

  void _openNotifications() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => NotificationsScreen(
          notificationProvider: _notificationProvider,
          languageProvider: _languageProvider,
        ),
      ),
    );
  }

  void _openFaq() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => FaqScreen(languageProvider: _languageProvider),
      ),
    );
  }

  void _openCategoryInSearch(SchemeCategory category) {
    _searchProvider.selectCategoryExplicit(category);
    setState(() => _selectedIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        _languageProvider,
        _authProvider,
        _bookmarkProvider,
      ]),
      builder: (context, _) {
        final strings = _languageProvider.strings;

        Widget rootScreen;
        if (!_splashDone) {
          rootScreen = SplashScreen(
            strings: strings,
            onFinished: () {
              if (mounted) setState(() => _splashDone = true);
            },
          );
        } else if (!_authProvider.isOnboardingCompleted) {
          rootScreen = OnboardingScreen(
            languageProvider: _languageProvider,
            onComplete: _authProvider.completeOnboarding,
          );
        } else if (!_authProvider.isAuthenticated) {
          rootScreen = AuthScreen(
            authProvider: _authProvider,
            languageProvider: _languageProvider,
          );
        } else {
          final bookmarkCount = _bookmarkProvider.totalCount;
          final destinations = <Widget>[
            GuideHomeScreen(
              bookmarkProvider: _bookmarkProvider,
              checklistProvider: _checklistProvider,
              languageProvider: _languageProvider,
              notificationProvider: _notificationProvider,
              userName: _authProvider.currentUser?.fullName ?? 'Citizen',
              onOpenScheme: _openSchemeDetail,
              onOpenCategoryInSearch: _openCategoryInSearch,
              onOpenSearchTab: () => setState(() => _selectedIndex = 1),
              onOpenSavedTab: () => setState(() => _selectedIndex = 2),
              onOpenEligibilityActivity: _openEligibilityActivity,
              onOpenCompare: _openCompare,
              onOpenActivityTracker: _openActivityTracker,
              onOpenNotifications: _openNotifications,
              onOpenFaq: _openFaq,
            ),
            SearchSchemesScreen(
              searchProvider: _searchProvider,
              bookmarkProvider: _bookmarkProvider,
              checklistProvider: _checklistProvider,
              languageProvider: _languageProvider,
              onOpenScheme: _openSchemeDetail,
            ),
            BookmarksScreen(
              bookmarkProvider: _bookmarkProvider,
              checklistProvider: _checklistProvider,
              languageProvider: _languageProvider,
              onOpenScheme: _openSchemeDetail,
              onExploreSchemes: () => setState(() => _selectedIndex = 1),
              onOpenCompare: _openCompare,
            ),
            ChecklistActivityScreen(
              checklistProvider: _checklistProvider,
              bookmarkProvider: _bookmarkProvider,
              languageProvider: _languageProvider,
              activityProvider: _activityProvider,
              onOpenScheme: _openSchemeDetail,
            ),
            ProfileSettingsScreen(
              authProvider: _authProvider,
              languageProvider: _languageProvider,
              onOpenNotifications: _openNotifications,
              onOpenActivity: _openActivityTracker,
              onOpenCompare: _openCompare,
              onOpenFaq: _openFaq,
            ),
          ];

          rootScreen = Scaffold(
            body: IndexedStack(index: _selectedIndex, children: destinations),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                NavigationDestination(
                  icon: const Icon(Icons.home_outlined),
                  selectedIcon: const Icon(Icons.home),
                  label: strings.navHome,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.search_outlined),
                  selectedIcon: const Icon(Icons.search),
                  label: strings.navSearch,
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: bookmarkCount > 0,
                    label: Text('$bookmarkCount'),
                    child: const Icon(Icons.bookmarks_outlined),
                  ),
                  selectedIcon: Badge(
                    isLabelVisible: bookmarkCount > 0,
                    label: Text('$bookmarkCount'),
                    child: const Icon(Icons.bookmarks),
                  ),
                  label: strings.navSaved,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.checklist_outlined),
                  selectedIcon: const Icon(Icons.checklist),
                  label: strings.navChecklist,
                ),
                NavigationDestination(
                  icon: const Icon(Icons.person_outline),
                  selectedIcon: const Icon(Icons.person),
                  label: strings.navMore,
                ),
              ],
            ),
          );
        }

        return MaterialApp(
          title: 'Savevia',
          navigatorKey: _navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: ThemeMode.system,
          home: rootScreen,
        );
      },
    );
  }
}
