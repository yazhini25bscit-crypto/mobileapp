import 'package:material_ui/material_ui.dart';

import '../core/theme/app_spacing.dart';
import '../core/utils/formatters.dart';
import '../models/app_notification.dart';
import '../providers/language_provider.dart';
import '../providers/notification_provider.dart';
import '../widgets/empty_state_view.dart';

/// Displays notification history and local alert preferences.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({
    super.key,
    required this.notificationProvider,
    required this.languageProvider,
  });

  final NotificationProvider notificationProvider;
  final LanguageProvider languageProvider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListenableBuilder(
      listenable: Listenable.merge([notificationProvider, languageProvider]),
      builder: (context, _) {
        final isTamil = languageProvider.isTamil;
        final strings = languageProvider.strings;
        final items = notificationProvider.items;

        return Scaffold(
          appBar: AppBar(
            title: Text(strings.notificationsTitle),
            actions: [
              if (notificationProvider.unreadCount > 0)
                TextButton(
                  onPressed: notificationProvider.markAllRead,
                  child: Text(isTamil ? 'அனைத்தையும் படி' : 'Mark Read'),
                ),
            ],
          ),
          body: ListView(
            padding: AppSpacing.pagePadding,
            children: [
              Card(
                child: ExpansionTile(
                  leading: const Icon(Icons.tune_outlined),
                  title: Text(strings.notificationSettings),
                  children: [
                    SwitchListTile(
                      title: Text(isTamil ? 'திட்ட நினைவூட்டல்கள்' : 'Scheme Reminders'),
                      value: notificationProvider.remindersEnabled,
                      onChanged: (v) =>
                          notificationProvider.setPreference(reminders: v),
                    ),
                    SwitchListTile(
                      title: Text(isTamil ? 'புதிய திட்டப் புதுப்பிப்புகள்' : 'Scheme Updates'),
                      value: notificationProvider.updatesEnabled,
                      onChanged: (v) =>
                          notificationProvider.setPreference(updates: v),
                    ),
                    SwitchListTile(
                      title: Text(isTamil ? 'நிலுவை ஆவண எச்சரிக்கைகள்' : 'Pending Documents'),
                      value: notificationProvider.pendingDocsEnabled,
                      onChanged: (v) =>
                          notificationProvider.setPreference(pendingDocs: v),
                    ),
                    SwitchListTile(
                      title: Text(isTamil ? 'கடைசி தேதி எச்சரிக்கைகள்' : 'Deadline Alerts'),
                      value: notificationProvider.deadlinesEnabled,
                      onChanged: (v) =>
                          notificationProvider.setPreference(deadlines: v),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        0,
                        AppSpacing.lg,
                        AppSpacing.md,
                      ),
                      child: SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () {
                            notificationProvider.triggerNotification(
                              title: 'Savevia Checklist Reminder',
                              titleTa: 'Savevia சரிபார்ப்பு நினைவூட்டல்',
                              body:
                                  'Review your bookmarked schemes and pending document steps today.',
                              bodyTa:
                                  'சேமிக்கப்பட்ட திட்டங்களின் ஆவணப் படிகளை இன்று சரிபார்க்கவும்.',
                              type: NotificationType.reminder,
                              isTamil: isTamil,
                            );
                          },
                          icon: const Icon(Icons.notifications_active_outlined),
                          label: Text(
                            isTamil
                                ? 'மாதிரி நினைவூட்டலை அனுப்பு'
                                : 'Send Test Reminder',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Text(
                    isTamil ? 'அறிவிப்பு வரலாறு' : 'Notification History',
                    style: theme.textTheme.titleLarge,
                  ),
                  const Spacer(),
                  if (items.isNotEmpty)
                    TextButton(
                      onPressed: notificationProvider.clearAll,
                      child: Text(isTamil ? 'அழி' : 'Clear All'),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              if (items.isEmpty)
                EmptyStateView(
                  icon: Icons.notifications_none_outlined,
                  title: isTamil ? 'அறிவிப்புகள் இல்லை' : 'No notifications yet',
                  message: isTamil
                      ? 'நினைவூட்டல்கள் மற்றும் கடைசி தேதி எச்சரிக்கைகள் இங்கே தோன்றும்.'
                      : 'Reminders, pending documents, and deadline updates will appear here.',
                )
              else
                for (final item in items) ...[
                  Card(
                    color: item.isRead
                        ? null
                        : theme.colorScheme.primaryContainer
                            .withValues(alpha: 0.35),
                    child: ListTile(
                      leading: Icon(
                        Icons.notifications_outlined,
                        color: item.isRead
                            ? theme.colorScheme.onSurfaceVariant
                            : theme.colorScheme.primary,
                      ),
                      title: Text(
                        isTamil ? item.titleTa : item.title,
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 2),
                          Text(isTamil ? item.bodyTa : item.body),
                          const SizedBox(height: 4),
                          Text(
                            '${isTamil ? item.type.labelTa : item.type.label} • ${Formatters.shortDate(item.createdAt)}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                      onTap: () => notificationProvider.markRead(item.id),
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
