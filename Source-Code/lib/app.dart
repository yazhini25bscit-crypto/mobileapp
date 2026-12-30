import 'package:material_ui/material_ui.dart';

import 'core/theme/app_spacing.dart';
import 'core/theme/app_theme.dart';

/// Root widget for the Savevia government scheme bookmark guide.
class SaveviaApp extends StatefulWidget {
  const SaveviaApp({super.key});

  @override
  State<SaveviaApp> createState() => _SaveviaAppState();
}

class _SaveviaAppState extends State<SaveviaApp> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    const pages = <Widget>[
      _ShellPlaceholder(
        title: 'Savevia Guide',
        subtitle: 'Focused digital guide for government schemes, examples, and next steps.',
        icon: Icons.account_balance_outlined,
      ),
      _ShellPlaceholder(
        title: 'Search Schemes',
        subtitle: 'Searchable catalog across benefits, documents, and citizen groups.',
        icon: Icons.search,
      ),
      _ShellPlaceholder(
        title: 'Scheme Bookmarks',
        subtitle: 'Organize saved schemes by status, priority, and personal notes.',
        icon: Icons.bookmarks_outlined,
      ),
      _ShellPlaceholder(
        title: 'Action Checklist',
        subtitle: 'Track document readiness and application steps.',
        icon: Icons.checklist_rtl_outlined,
      ),
    ];

    return MaterialApp(
      title: 'Savevia',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      home: Scaffold(
        body: IndexedStack(index: _selectedIndex, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (index) => setState(() => _selectedIndex = index),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.explore_outlined),
              selectedIcon: Icon(Icons.explore),
              label: 'Guide',
            ),
            NavigationDestination(
              icon: Icon(Icons.search_outlined),
              selectedIcon: Icon(Icons.search),
              label: 'Search',
            ),
            NavigationDestination(
              icon: Icon(Icons.bookmarks_outlined),
              selectedIcon: Icon(Icons.bookmarks),
              label: 'Bookmarks',
            ),
            NavigationDestination(
              icon: Icon(Icons.checklist_outlined),
              selectedIcon: Icon(Icons.checklist),
              label: 'Checklist',
            ),
          ],
        ),
      ),
    );
  }
}

class _ShellPlaceholder extends StatelessWidget {
  const _ShellPlaceholder({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: Center(
        child: Padding(
          padding: AppSpacing.pagePadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 48, color: theme.colorScheme.primary),
              const SizedBox(height: AppSpacing.md),
              Text(title, style: theme.textTheme.headlineMedium),
              const SizedBox(height: AppSpacing.sm),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
