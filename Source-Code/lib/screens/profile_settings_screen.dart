import 'package:material_ui/material_ui.dart';

import '../core/l10n/app_strings.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_spacing.dart';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';

/// Citizen profile editor, Tamil/English settings, notification shortcut, privacy policy, and logout.
class ProfileSettingsScreen extends StatefulWidget {
  const ProfileSettingsScreen({
    super.key,
    required this.authProvider,
    required this.languageProvider,
    required this.onOpenNotifications,
    required this.onOpenActivity,
    required this.onOpenCompare,
    required this.onOpenFaq,
  });

  final AuthProvider authProvider;
  final LanguageProvider languageProvider;
  final VoidCallback onOpenNotifications;
  final VoidCallback onOpenActivity;
  final VoidCallback onOpenCompare;
  final VoidCallback onOpenFaq;

  @override
  State<ProfileSettingsScreen> createState() => _ProfileSettingsScreenState();
}

class _ProfileSettingsScreenState extends State<ProfileSettingsScreen> {
  void _showEditProfileSheet() {
    final user = widget.authProvider.currentUser;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.fullName);
    final ageCtrl = TextEditingController(text: '${user.age}');
    var state = user.state;
    var occupation = user.occupation;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final inset = MediaQuery.of(context).viewInsets.bottom;
        return StatefulBuilder(
          builder: (context, setModalState) => Padding(
            padding: EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg + inset,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  widget.languageProvider.strings.editProfile,
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: widget.languageProvider.strings.fullName,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                TextField(
                  controller: ageCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Age'),
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: state,
                  decoration: const InputDecoration(labelText: 'State'),
                  items: const [
                    'Tamil Nadu',
                    'Kerala',
                    'Karnataka',
                    'Maharashtra',
                    'Delhi',
                    'Other State / UT',
                  ]
                      .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => state = v);
                  },
                ),
                const SizedBox(height: AppSpacing.sm),
                DropdownButtonFormField<String>(
                  initialValue: occupation,
                  decoration: const InputDecoration(labelText: 'Occupation'),
                  items: const [
                    'Student / Youth',
                    'Farmer',
                    'Woman / Caregiver',
                    'Artisan / Small Business',
                    'Senior Citizen (60+)',
                    'Home Seeker',
                  ]
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (v) {
                    if (v != null) setModalState(() => occupation = v);
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: () async {
                    final parsedAge = int.tryParse(ageCtrl.text.trim()) ?? 24;
                    await widget.authProvider.updateProfile(
                      fullName: nameCtrl.text,
                      state: state,
                      occupation: occupation,
                      age: parsedAge.clamp(1, 100),
                    );
                    if (context.mounted) Navigator.of(context).pop();
                  },
                  child: Text(widget.languageProvider.strings.saveChanges),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showPrivacyPolicy() {
    final isTamil = widget.languageProvider.isTamil;
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(widget.languageProvider.strings.privacyPolicy),
        content: Text(
          isTamil
              ? 'Savevia உங்கள் புக்மார்க்குகள், ஆவணச் சரிபார்ப்பு பட்டியல்கள் மற்றும் சுயவிவரத் தகவல்களை உங்கள் சாதனத்தில் உள்ள SQLite தரவுத்தளத்தில் மட்டுமே சேமிக்கிறது. எந்தவொரு தனிப்பட்ட தகவலும் மூன்றாம் தரப்பினருடன் பகிரப்படுவதில்லை.'
              : 'Savevia stores your bookmarks, document checklists, notes, and profile details locally on your device using SQLite. No personal data is sold or transmitted to external tracking servers.',
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SafeArea(
      child: ListenableBuilder(
        listenable: Listenable.merge([
          widget.authProvider,
          widget.languageProvider,
        ]),
        builder: (context, _) {
          final user = widget.authProvider.currentUser;
          final strings = widget.languageProvider.strings;
          final isTamil = widget.languageProvider.isTamil;

          return ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Container(
                padding: AppSpacing.cardPadding,
                decoration: BoxDecoration(
                  gradient: AppColors.brandGradient,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white,
                      child: Text(
                        (user?.fullName.isNotEmpty ?? false)
                            ? user!.fullName[0].toUpperCase()
                            : 'S',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user?.fullName ?? 'Citizen User',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            '${user?.state ?? 'Tamil Nadu'} • ${user?.occupation ?? ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white.withValues(alpha: 0.9),
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _showEditProfileSheet,
                      icon: const Icon(Icons.edit_outlined, color: Colors.white),
                      tooltip: strings.editProfile,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Card(
                child: Padding(
                  padding: AppSpacing.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.chooseLanguage,
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: AppSpacing.sm),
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
                        onSelectionChanged: (sel) =>
                            widget.languageProvider.setLanguage(sel.first),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      leading: const Icon(Icons.analytics_outlined),
                      title: Text(strings.activityTracker),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: widget.onOpenActivity,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.compare_arrows_outlined),
                      title: Text(strings.compareSchemes),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: widget.onOpenCompare,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.notifications_outlined),
                      title: Text(strings.notificationSettings),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: widget.onOpenNotifications,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.help_outline),
                      title: Text(strings.helpFaqTitle),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: widget.onOpenFaq,
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.privacy_tip_outlined),
                      title: Text(strings.privacyPolicy),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _showPrivacyPolicy,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              OutlinedButton.icon(
                onPressed: widget.authProvider.logout,
                icon: const Icon(Icons.logout),
                label: Text(
                  isTamil ? strings.logout : '${strings.logout} (${user?.isGuest == true ? 'Guest' : 'Account'})',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
