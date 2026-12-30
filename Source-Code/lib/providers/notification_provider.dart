import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_notification.dart';
import '../services/database_service.dart';
import '../services/storage_service.dart';

/// Manages local notifications, reminder preferences, and notification history.
class NotificationProvider extends ChangeNotifier {
  NotificationProvider(this._db, this._storage);

  final DatabaseService _db;
  final StorageService _storage;
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  final List<AppNotificationItem> _items = [];
  bool _pluginReady = false;
  bool _remindersEnabled = true;
  bool _updatesEnabled = true;
  bool _pendingDocsEnabled = true;
  bool _deadlinesEnabled = true;

  List<AppNotificationItem> get items => List<AppNotificationItem>.unmodifiable(_items);
  int get unreadCount => _items.where((i) => !i.isRead).length;
  bool get remindersEnabled => _remindersEnabled;
  bool get updatesEnabled => _updatesEnabled;
  bool get pendingDocsEnabled => _pendingDocsEnabled;
  bool get deadlinesEnabled => _deadlinesEnabled;

  Future<void> load() async {
    final prefs = await _storage.loadNotificationPrefs();
    _remindersEnabled = prefs['reminders'] ?? true;
    _updatesEnabled = prefs['updates'] ?? true;
    _pendingDocsEnabled = prefs['pendingDocs'] ?? true;
    _deadlinesEnabled = prefs['deadlines'] ?? true;

    final stored = await _db.getNotifications();
    _items
      ..clear()
      ..addAll(stored);

    if (_items.isEmpty) {
      await _seedStarterNotifications();
    }

    await _initPlugin();
    notifyListeners();
  }

  Future<void> _initPlugin() async {
    if (kIsWeb) return;
    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(settings: initSettings);
      _pluginReady = true;
    } catch (_) {
      _pluginReady = false;
    }
  }

  Future<void> _seedStarterNotifications() async {
    final starter = [
      AppNotificationItem(
        id: 'notif-welcome-1',
        title: 'Document Readiness Reminder',
        titleTa: 'ஆவணத் தயார்நிலை நினைவூட்டல்',
        body:
            'Verify Aadhaar mobile linking and NPCI bank seeding before applying for DBT schemes.',
        bodyTa:
            'DBT திட்டங்களுக்கு விண்ணப்பிப்பதற்கு முன் ஆதார் மொபைல் இணைப்பைச் சரிபார்க்கவும்.',
        type: NotificationType.pendingDocs,
        createdAt: DateTime.now().subtract(const Duration(hours: 2)),
      ),
      AppNotificationItem(
        id: 'notif-update-2',
        title: 'Post-Matric Scholarship Verified',
        titleTa: 'போஸ்ட்-மெட்ரிக் உதவித்தொகை புதுப்பிப்பு',
        body:
            'Portal verification dates updated for December 2026 academic cycle.',
        bodyTa:
            'டிசம்பர் 2026 கல்வி ஆண்டுக்கான இணையதள சரிபார்ப்பு தேதிகள் புதுப்பிக்கப்பட்டுள்ளன.',
        type: NotificationType.schemeUpdate,
        schemeId: 'nsp-post-matric',
        createdAt: DateTime.now().subtract(const Duration(hours: 6)),
      ),
      AppNotificationItem(
        id: 'notif-deadline-3',
        title: 'Ayushman e-KYC Window Active',
        titleTa: 'ஆயுஷ்மான் e-KYC நினைவூட்டல்',
        body:
            'Complete family Ayushman e-KYC in advance to avoid hospital admission delays.',
        bodyTa:
            'மருத்துவமனை தாமதங்களைத் தவிர்க்க ஆயுஷ்மான் e-KYC முன்கூட்டியே முடிக்கவும்.',
        type: NotificationType.deadline,
        schemeId: 'pmjay-ayushman-health',
        createdAt: DateTime.now().subtract(const Duration(days: 1)),
      ),
    ];

    for (final item in starter) {
      await _db.insertNotification(item);
      _items.add(item);
    }
  }

  bool _isTypeAllowed(NotificationType type) {
    return switch (type) {
      NotificationType.reminder => _remindersEnabled,
      NotificationType.schemeUpdate => _updatesEnabled,
      NotificationType.pendingDocs => _pendingDocsEnabled,
      NotificationType.deadline => _deadlinesEnabled,
    };
  }

  Future<void> triggerNotification({
    required String title,
    required String titleTa,
    required String body,
    required String bodyTa,
    required NotificationType type,
    String? schemeId,
    bool isTamil = false,
  }) async {
    if (!_isTypeAllowed(type)) return;

    final item = AppNotificationItem(
      id: 'notif-${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      titleTa: titleTa,
      body: body,
      bodyTa: bodyTa,
      type: type,
      schemeId: schemeId,
      createdAt: DateTime.now(),
    );

    _items.insert(0, item);
    notifyListeners();
    await _db.insertNotification(item);

    if (_pluginReady) {
      try {
        const androidDetails = AndroidNotificationDetails(
          'savevia_reminders',
          'Savevia Scheme Alerts',
          channelDescription:
              'Reminders for bookmarked schemes, documents, and deadlines',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        );
        const details = NotificationDetails(android: androidDetails);
        await _plugin.show(
          id: DateTime.now().millisecondsSinceEpoch % 100000,
          title: isTamil ? titleTa : title,
          body: isTamil ? bodyTa : body,
          notificationDetails: details,
        );
      } catch (_) {
        // Ignore platform channel errors in headless/test environments.
      }
    }
  }

  Future<void> setPreference({
    bool? reminders,
    bool? updates,
    bool? pendingDocs,
    bool? deadlines,
  }) async {
    _remindersEnabled = reminders ?? _remindersEnabled;
    _updatesEnabled = updates ?? _updatesEnabled;
    _pendingDocsEnabled = pendingDocs ?? _pendingDocsEnabled;
    _deadlinesEnabled = deadlines ?? _deadlinesEnabled;
    notifyListeners();
    await _storage.saveNotificationPrefs({
      'reminders': _remindersEnabled,
      'updates': _updatesEnabled,
      'pendingDocs': _pendingDocsEnabled,
      'deadlines': _deadlinesEnabled,
    });
  }

  Future<void> markRead(String id) async {
    for (var i = 0; i < _items.length; i++) {
      if (_items[i].id == id) {
        _items[i] = _items[i].copyWith(isRead: true);
      }
    }
    notifyListeners();
    await _db.markNotificationRead(id);
  }

  Future<void> markAllRead() async {
    for (var i = 0; i < _items.length; i++) {
      _items[i] = _items[i].copyWith(isRead: true);
    }
    notifyListeners();
    await _db.markAllNotificationsRead();
  }

  Future<void> clearAll() async {
    _items.clear();
    notifyListeners();
    await _db.clearNotifications();
  }
}
