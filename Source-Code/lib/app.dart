import 'package:material_ui/material_ui.dart';

import 'core/constants/scheme_categories.dart';
import 'core/theme/app_theme.dart';
import 'models/scheme.dart';
import 'providers/bookmark_provider.dart';
import 'providers/checklist_provider.dart';
import 'providers/search_filter_provider.dart';
import 'screens/bookmarks_screen.dart';
import 'screens/checklist_activity_screen.dart';
import 'screens/eligibility_matcher_screen.dart';
import 'screens/guide_home_screen.dart';
import 'screens/scheme_detail_screen.dart';
import 'screens/search_schemes_screen.dart';
import 'services/storage_service.dart';

/// Root Savevia application coordinating state providers, navigation, and detail flows.
class SaveviaApp extends StatefulWidget {
  const SaveviaApp({super.key, this.storageService});

  final StorageService? storageService;

  @override
  State<SaveviaApp> createState() => _SaveviaAppState();
}

class _SaveviaAppState extends State<SaveviaApp> {
  late final StorageService _storage;
  late final BookmarkProvider _bookmarkProvider;
  late final ChecklistProvider _checklistProvider;
  late final SearchFilterProvider _searchProvider;
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _storage = widget.storageService ?? StorageService();
    _bookmarkProvider = BookmarkProvider(_storage)..load();
    _checklistProvider = ChecklistProvider(_storage)..load();
    _searchProvider = SearchFilterProvider(_storage)..load();
  }

  @override
  void dispose() {
    _bookmarkProvider.dispose();
    _checklistProvider.dispose();
    _searchProvider.dispose();
    super.dispose();
  }

  void _openSchemeDetail(Scheme scheme) {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => SchemeDetailScreen(
          scheme: scheme,
          bookmarkProvider: _bookmarkProvider,
          checklistProvider: _checklistProvider,
        ),
      ),
    );
  }

  void _openEligibilityActivity() {
    _navigatorKey.currentState?.push(
      MaterialPageRoute<void>(
        builder: (_) => EligibilityMatcherScreen(
          bookmarkProvider: _bookmarkProvider,
          onOpenScheme: _openSchemeDetail,
        ),
      ),
    );
  }

  void _openCategoryInSearch(SchemeCategory category) {
    _searchProvider.selectCategoryExplicit(category);
    setState(() => _selectedIndex = 1);
  }

  @override
  Widget build(BuildContext context) {
    final destinations = <Widget>[
      GuideHomeScreen(
        bookmarkProvider: _bookmarkProvider,
        checklistProvider: _checklistProvider,
        onOpenScheme: _openSchemeDetail,
        onOpenCategoryInSearch: _openCategoryInSearch,
        onOpenEligibilityActivity: _openEligibilityActivity,
      ),
      SearchSchemesScreen(
        searchProvider: _searchProvider,
        bookmarkProvider: _bookmarkProvider,
        checklistProvider: _checklistProvider,
        onOpenScheme: _openSchemeDetail,
      ),
      BookmarksScreen(
        bookmarkProvider: _bookmarkProvider,
        checklistProvider: _checklistProvider,
        onOpenScheme: _openSchemeDetail,
        onExploreSchemes: () => setState(() => _selectedIndex = 1),
      ),
      ChecklistActivityScreen(
        checklistProvider: _checklistProvider,
        bookmarkProvider: _bookmarkProvider,
        onOpenScheme: _openSchemeDetail,
      ),
    ];

    return MaterialApp(
      title: 'Savevia',
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: ListenableBuilder(
        listenable: _bookmarkProvider,
        builder: (context, _) {
          final bookmarkCount = _bookmarkProvider.totalCount;
          return Scaffold(
            body: IndexedStack(index: _selectedIndex, children: destinations),
            bottomNavigationBar: NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (index) =>
                  setState(() => _selectedIndex = index),
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Guide',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.search_outlined),
                  selectedIcon: Icon(Icons.search),
                  label: 'Search',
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
                  label: 'Bookmarks',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.checklist_outlined),
                  selectedIcon: Icon(Icons.checklist),
                  label: 'Checklist',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
