import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../providers/language_provider.dart';

/// Three-step onboarding walkthrough with built-in Tamil and English language selection.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.languageProvider,
    required this.onComplete,
  });

  final LanguageProvider languageProvider;
  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goNext() {
    if (_currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.languageProvider,
      builder: (context, _) {
        final strings = widget.languageProvider.strings;
        final slides = [
          (
            icon: Icons.search_rounded,
            color: AppColors.primary,
            title: strings.onboarding1Title,
            body: strings.onboarding1Body,
          ),
          (
            icon: Icons.bookmarks_rounded,
            color: AppColors.secondary,
            title: strings.onboarding2Title,
            body: strings.onboarding2Body,
          ),
          (
            icon: Icons.fact_check_rounded,
            color: AppColors.tertiary,
            title: strings.onboarding3Title,
            body: strings.onboarding3Body,
          ),
        ];

        return Scaffold(
          body: SafeArea(
            child: Padding(
              padding: AppSpacing.pagePadding,
              child: Column(
                children: [
                  Row(
                    children: [
                      SegmentedButton<AppLanguage>(
                        segments: const [
                          ButtonSegment(
                            value: AppLanguage.english,
                            label: Text('English'),
                          ),
                          ButtonSegment(
                            value: AppLanguage.tamil,
                            label: Text('தமிழ்'),
                          ),
                        ],
                        selected: {widget.languageProvider.language},
                        onSelectionChanged: (sel) {
                          widget.languageProvider.setLanguage(sel.first);
                        },
                      ),
                      const Spacer(),
                      TextButton(
                        onPressed: widget.onComplete,
                        child: Text(strings.skip),
                      ),
                    ],
                  ),
                  Expanded(
                    child: PageView.builder(
                      controller: _pageController,
                      itemCount: slides.length,
                      onPageChanged: (index) =>
                          setState(() => _currentPage = index),
                      itemBuilder: (context, index) {
                        final slide = slides[index];
                        return Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 124,
                              height: 124,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    slide.color.withValues(alpha: 0.16),
                                    AppColors.secondary.withValues(alpha: 0.14),
                                  ],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                slide.icon,
                                size: 60,
                                color: slide.color,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xl),
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineMedium,
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              slide.body,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge,
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 0; i < slides.length; i++)
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          width: _currentPage == i ? 24 : 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: _currentPage == i
                                ? AppColors.primary
                                : AppColors.lightOutline,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _goNext,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        _currentPage == slides.length - 1
                            ? strings.getStarted
                            : strings.next,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
