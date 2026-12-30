import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/app_preferences.dart';
import 'pos_theme.dart';

part 'theme_provider.g.dart';

/// Holds the active [AppThemeColor] across the application, persisted in
/// [AppPreferences].
@riverpod
class ThemeColor extends _$ThemeColor {
  @override
  AppThemeColor build() => AppPreferences.themeColor;

  void select(AppThemeColor color) {
    state = color;
    AppPreferences.setThemeColor(color);
  }
}
