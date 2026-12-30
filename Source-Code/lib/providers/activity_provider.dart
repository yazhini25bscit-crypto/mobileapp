import 'package:material_ui/material_ui.dart';

import '../models/activity_log.dart';
import '../models/scheme.dart';
import '../services/database_service.dart';

/// Tracks recently viewed schemes and citizen activity history in SQLite.
class ActivityProvider extends ChangeNotifier {
  ActivityProvider(this._db);

  final DatabaseService _db;
  final List<ActivityLogEntry> _history = [];

  List<ActivityLogEntry> get history => List<ActivityLogEntry>.unmodifiable(_history);

  List<String> get recentlyViewedSchemeIds {
    final seen = <String>{};
    final ids = <String>[];
    for (final entry in _history) {
      if (entry.actionType == ActivityActionType.viewed &&
          entry.schemeId != null &&
          seen.add(entry.schemeId!)) {
        ids.add(entry.schemeId!);
      }
    }
    return ids;
  }

  Future<void> load() async {
    final loaded = await _db.getActivities();
    _history
      ..clear()
      ..addAll(loaded);
    notifyListeners();
  }

  Future<void> logEvent({
    required ActivityActionType actionType,
    required String title,
    String? schemeId,
  }) async {
    final entry = ActivityLogEntry(
      id: 'act-${DateTime.now().microsecondsSinceEpoch}',
      actionType: actionType,
      schemeId: schemeId,
      title: title,
      createdAt: DateTime.now(),
    );
    _history.insert(0, entry);
    if (_history.length > 50) {
      _history.removeRange(50, _history.length);
    }
    notifyListeners();
    await _db.insertActivity(entry);
  }

  Future<void> recordSchemeView(Scheme scheme) {
    return logEvent(
      actionType: ActivityActionType.viewed,
      title: scheme.title,
      schemeId: scheme.id,
    );
  }

  Future<void> clearHistory() async {
    _history.clear();
    notifyListeners();
    await _db.clearActivities();
  }
}
