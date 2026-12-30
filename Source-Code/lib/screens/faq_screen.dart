import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../data/faq_data.dart';
import '../providers/language_provider.dart';

/// Bilingual Help & FAQ screen in Tamil and English.
class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key, required this.languageProvider});

  final LanguageProvider languageProvider;

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.languageProvider,
      builder: (context, _) {
        final isTamil = widget.languageProvider.isTamil;
        final strings = widget.languageProvider.strings;
        final qLower = _query.trim().toLowerCase();
        final filtered = saveviaFaqItems.where((item) {
          if (qLower.isEmpty) return true;
          return item.questionEn.toLowerCase().contains(qLower) ||
              item.answerEn.toLowerCase().contains(qLower) ||
              item.questionTa.toLowerCase().contains(qLower) ||
              item.answerTa.toLowerCase().contains(qLower);
        }).toList();

        return Scaffold(
          appBar: AppBar(title: Text(strings.helpFaqTitle)),
          body: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search),
                  hintText: isTamil
                      ? 'கேள்விகளைத் தேடு...'
                      : 'Search help questions...',
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              for (final item in filtered) ...[
                Card(
                  child: ExpansionTile(
                    title: Text(isTamil ? item.questionTa : item.questionEn),
                    childrenPadding: const EdgeInsets.fromLTRB(
                      AppSpacing.lg,
                      0,
                      AppSpacing.lg,
                      AppSpacing.lg,
                    ),
                    children: [
                      Text(isTamil ? item.answerTa : item.answerEn),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
              ],
            ],
          ),
        );
      },
    );
  }
}
