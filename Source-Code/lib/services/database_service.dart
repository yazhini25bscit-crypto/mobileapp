import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/activity_log.dart';
import '../models/app_notification.dart';
import '../models/scheme.dart';
import '../models/user_account.dart';

/// SQLite-backed persistence layer for users, schemes, bookmarks, checklists,
/// preferences, activity history, and notifications.
///
/// Falls back cleanly to an in-memory store on web or headless widget tests
/// where native SQLite bindings are not initialized.
class DatabaseService {
  DatabaseService({bool useInMemory = false}) : _forceInMemory = useInMemory;

  final bool _forceInMemory;
  Database? _db;
  bool _fallbackActive = false;

  // In-memory store mirrors SQLite tables when running on Web / unit tests.
  final Map<String, UserAccount> _memUsers = {};
  final Map<String, String> _memPreferences = {};
  final List<ActivityLogEntry> _memActivities = [];
  final List<AppNotificationItem> _memNotifications = [];
  final Map<String, Map<String, dynamic>> _memSchemes = {};

  Future<Database?> _getDatabase() async {
    if (_forceInMemory || kIsWeb || _fallbackActive) return null;
    if (_db != null) return _db;

    try {
      final dbDir = await getDatabasesPath();
      final dbPath = p.join(dbDir, 'savevia_v1.db');
      _db = await openDatabase(
        dbPath,
        version: 1,
        onCreate: (db, version) async {
          await db.execute('''
            CREATE TABLE users (
              id TEXT PRIMARY KEY,
              full_name TEXT NOT NULL,
              email TEXT UNIQUE NOT NULL,
              password_hash TEXT NOT NULL,
              state TEXT NOT NULL,
              occupation TEXT NOT NULL,
              age INTEGER NOT NULL,
              is_guest INTEGER NOT NULL DEFAULT 0,
              created_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE schemes (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              category TEXT NOT NULL,
              ministry TEXT NOT NULL,
              official_url TEXT NOT NULL,
              verified_date TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE bookmarks (
              scheme_id TEXT PRIMARY KEY,
              status TEXT NOT NULL,
              personal_note TEXT NOT NULL,
              is_pinned INTEGER NOT NULL DEFAULT 0,
              saved_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE checklist_progress (
              item_id TEXT PRIMARY KEY,
              scheme_id TEXT NOT NULL,
              completed INTEGER NOT NULL DEFAULT 0,
              updated_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE preferences (
              pref_key TEXT PRIMARY KEY,
              pref_value TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE activity_history (
              id TEXT PRIMARY KEY,
              action_type TEXT NOT NULL,
              scheme_id TEXT,
              title TEXT NOT NULL,
              created_at TEXT NOT NULL
            )
          ''');
          await db.execute('''
            CREATE TABLE notifications (
              id TEXT PRIMARY KEY,
              title TEXT NOT NULL,
              title_ta TEXT NOT NULL,
              body TEXT NOT NULL,
              body_ta TEXT NOT NULL,
              type TEXT NOT NULL,
              scheme_id TEXT,
              created_at TEXT NOT NULL,
              is_read INTEGER NOT NULL DEFAULT 0
            )
          ''');
        },
      );
      return _db;
    } catch (_) {
      _fallbackActive = true;
      return null;
    }
  }

  // --- Schemes seeding ---

  Future<void> seedSchemes(List<Scheme> schemes) async {
    final db = await _getDatabase();
    if (db == null) {
      for (final s in schemes) {
        _memSchemes[s.id] = {
          'id': s.id,
          'title': s.title,
          'category': s.category.id,
          'ministry': s.ministry,
          'official_url': s.officialUrl,
          'verified_date': s.verifiedDate,
        };
      }
      return;
    }
    final batch = db.batch();
    for (final s in schemes) {
      batch.insert(
        'schemes',
        {
          'id': s.id,
          'title': s.title,
          'category': s.category.id,
          'ministry': s.ministry,
          'official_url': s.officialUrl,
          'verified_date': s.verifiedDate,
        },
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<int> countSeededSchemes() async {
    final db = await _getDatabase();
    if (db == null) return _memSchemes.length;
    final res = await db.rawQuery('SELECT COUNT(*) as cnt FROM schemes');
    return (res.first['cnt'] as int?) ?? 0;
  }

  // --- Users ---

  Future<void> upsertUser(UserAccount user) async {
    final db = await _getDatabase();
    if (db == null) {
      _memUsers[user.email.toLowerCase()] = user;
      return;
    }
    await db.insert(
      'users',
      user.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<UserAccount?> findUserByEmail(String email) async {
    final normalized = email.trim().toLowerCase();
    final db = await _getDatabase();
    if (db == null) return _memUsers[normalized];
    final rows = await db.query(
      'users',
      where: 'LOWER(email) = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  Future<UserAccount?> findUserById(String id) async {
    final db = await _getDatabase();
    if (db == null) {
      for (final u in _memUsers.values) {
        if (u.id == id) return u;
      }
      return null;
    }
    final rows = await db.query('users', where: 'id = ?', whereArgs: [id], limit: 1);
    if (rows.isEmpty) return null;
    return UserAccount.fromMap(rows.first);
  }

  // --- Preferences ---

  Future<void> setPreference(String key, String value) async {
    final db = await _getDatabase();
    if (db == null) {
      _memPreferences[key] = value;
      return;
    }
    await db.insert(
      'preferences',
      {'pref_key': key, 'pref_value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getPreference(String key) async {
    final db = await _getDatabase();
    if (db == null) return _memPreferences[key];
    final rows = await db.query(
      'preferences',
      where: 'pref_key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    return rows.first['pref_value'] as String?;
  }

  // --- Activity History ---

  Future<void> insertActivity(ActivityLogEntry entry) async {
    final db = await _getDatabase();
    if (db == null) {
      _memActivities.insert(0, entry);
      if (_memActivities.length > 50) {
        _memActivities.removeRange(50, _memActivities.length);
      }
      return;
    }
    await db.insert(
      'activity_history',
      entry.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<ActivityLogEntry>> getActivities({int limit = 30}) async {
    final db = await _getDatabase();
    if (db == null) {
      return _memActivities.take(limit).toList(growable: false);
    }
    final rows = await db.query(
      'activity_history',
      orderBy: 'created_at DESC',
      limit: limit,
    );
    return rows.map(ActivityLogEntry.fromMap).toList(growable: false);
  }

  Future<void> clearActivities() async {
    final db = await _getDatabase();
    if (db == null) {
      _memActivities.clear();
      return;
    }
    await db.delete('activity_history');
  }

  // --- Notifications ---

  Future<void> insertNotification(AppNotificationItem item) async {
    final db = await _getDatabase();
    if (db == null) {
      _memNotifications.removeWhere((n) => n.id == item.id);
      _memNotifications.insert(0, item);
      return;
    }
    await db.insert(
      'notifications',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<AppNotificationItem>> getNotifications() async {
    final db = await _getDatabase();
    if (db == null) {
      return List<AppNotificationItem>.unmodifiable(_memNotifications);
    }
    final rows = await db.query(
      'notifications',
      orderBy: 'created_at DESC',
    );
    return rows.map(AppNotificationItem.fromMap).toList(growable: false);
  }

  Future<void> markNotificationRead(String id) async {
    final db = await _getDatabase();
    if (db == null) {
      for (var i = 0; i < _memNotifications.length; i++) {
        if (_memNotifications[i].id == id) {
          _memNotifications[i] = _memNotifications[i].copyWith(isRead: true);
        }
      }
      return;
    }
    await db.update(
      'notifications',
      {'is_read': 1},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> markAllNotificationsRead() async {
    final db = await _getDatabase();
    if (db == null) {
      for (var i = 0; i < _memNotifications.length; i++) {
        _memNotifications[i] = _memNotifications[i].copyWith(isRead: true);
      }
      return;
    }
    await db.update('notifications', {'is_read': 1});
  }

  Future<void> clearNotifications() async {
    final db = await _getDatabase();
    if (db == null) {
      _memNotifications.clear();
      return;
    }
    await db.delete('notifications');
  }
}
