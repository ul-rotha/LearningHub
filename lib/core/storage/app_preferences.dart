import 'package:shared_preferences/shared_preferences.dart';

import '../layout/catalog_columns_provider.dart';
import '../localization/app_language.dart';
import '../theme/pos_theme.dart';

/// Simple static wrapper around [SharedPreferences] for app settings.
class AppPreferences {
  AppPreferences._();

  static const _themeColorKey = 'settings.theme_color';
  static const _languageKey = 'settings.language';
  static const _catalogColumnsKey = 'settings.catalog_columns';
  static const _tableManagementKey = 'settings.table_management';

  static SharedPreferences? _prefs;

  /// Initializes [SharedPreferences] once at app startup.
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Theme color
  static AppThemeColor get themeColor {
    final saved = _prefs?.getString(_themeColorKey);
    for (final color in AppThemeColor.values) {
      if (color.name == saved) return color;
    }
    return AppThemeColor.navyBlue;
  }

  static Future<void> setThemeColor(AppThemeColor color) async {
    await _prefs?.setString(_themeColorKey, color.name);
  }

  // Language
  static AppLanguage get language {
    final saved = _prefs?.getString(_languageKey);
    return saved != null ? AppLanguage.fromCode(saved) : AppLanguage.english;
  }

  static Future<void> setLanguage(AppLanguage language) async {
    await _prefs?.setString(_languageKey, language.code);
  }

  // POS catalog grid columns
  static CatalogColumnsOption get catalogColumns {
    final saved = _prefs?.getString(_catalogColumnsKey);
    for (final option in CatalogColumnsOption.values) {
      if (option.name == saved) return option;
    }
    return CatalogColumnsOption.auto;
  }

  static Future<void> setCatalogColumns(CatalogColumnsOption option) async {
    await _prefs?.setString(_catalogColumnsKey, option.name);
  }

  // Table management (enable/disable)
  static bool get tableManagementEnabled {
    return _prefs?.getBool(_tableManagementKey) ?? true;
  }

  static Future<void> setTableManagementEnabled(bool enabled) async {
    await _prefs?.setBool(_tableManagementKey, enabled);
  }
}
