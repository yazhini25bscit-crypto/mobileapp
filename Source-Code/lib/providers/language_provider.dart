import 'package:material_ui/material_ui.dart';

import '../../services/storage_service.dart';
import '../core/l10n/app_strings.dart';

/// Persists and notifies listeners on Tamil / English language changes.
class LanguageProvider extends ChangeNotifier {
  LanguageProvider(this._storage);

  final StorageService _storage;
  AppLanguage _language = AppLanguage.english;

  AppLanguage get language => _language;
  bool get isTamil => _language == AppLanguage.tamil;
  AppStrings get strings => AppStrings(_language);

  Future<void> load() async {
    final code = await _storage.loadLanguageCode();
    _language = AppLanguage.fromCode(code);
    notifyListeners();
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (_language == language) return;
    _language = language;
    notifyListeners();
    await _storage.saveLanguageCode(language.code);
  }
}
