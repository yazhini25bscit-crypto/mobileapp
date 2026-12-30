import 'package:material_ui/material_ui.dart';

import '../data/universal_checklist_data.dart';
import '../models/checklist_item.dart';
import '../models/scheme.dart';
import '../services/storage_service.dart';

/// Tracks completion state for universal readiness items and scheme next steps.
class ChecklistProvider extends ChangeNotifier {
  ChecklistProvider(this._storage);

  final StorageService _storage;
  final Set<String> _completedStepIds = {};
  final Set<String> _completedUniversalIds = {};
  bool _loaded = false;

  bool get isLoaded => _loaded;
  Set<String> get completedStepIds => Set<String>.unmodifiable(_completedStepIds);

  List<ReadinessChecklistItem> get universalItems {
    return universalReadinessItems
        .map(
          (item) => item.copyWith(
            isCompleted: _completedUniversalIds.contains(item.id),
          ),
        )
        .toList(growable: false);
  }

  int get universalCompletedCount => _completedUniversalIds.length;
  int get universalTotalCount => universalReadinessItems.length;

  bool isStepCompleted(String stepId) => _completedStepIds.contains(stepId);

  int completedStepsForScheme(Scheme scheme) {
    return scheme.nextSteps
        .where((step) => _completedStepIds.contains(step.id))
        .length;
  }

  Future<void> load() async {
    final steps = await _storage.loadCompletedSteps();
    final universal = await _storage.loadUniversalSteps();
    _completedStepIds
      ..clear()
      ..addAll(steps);
    _completedUniversalIds
      ..clear()
      ..addAll(universal);
    _loaded = true;
    notifyListeners();
  }

  Future<void> toggleStep(String stepId) async {
    if (_completedStepIds.contains(stepId)) {
      _completedStepIds.remove(stepId);
    } else {
      _completedStepIds.add(stepId);
    }
    notifyListeners();
    await _storage.saveCompletedSteps(_completedStepIds);
  }

  Future<void> toggleUniversalItem(String itemId) async {
    if (_completedUniversalIds.contains(itemId)) {
      _completedUniversalIds.remove(itemId);
    } else {
      _completedUniversalIds.add(itemId);
    }
    notifyListeners();
    await _storage.saveUniversalSteps(_completedUniversalIds);
  }

  Future<void> resetSchemeSteps(Scheme scheme) async {
    for (final step in scheme.nextSteps) {
      _completedStepIds.remove(step.id);
    }
    notifyListeners();
    await _storage.saveCompletedSteps(_completedStepIds);
  }
}
