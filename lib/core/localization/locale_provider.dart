import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../storage/app_preferences.dart';
import 'app_language.dart';

part 'locale_provider.g.dart';

/// Holds the active [AppLanguage] across the application, persisted in
/// [AppPreferences].
@riverpod
class AppLocale extends _$AppLocale {
  @override
  AppLanguage build() => AppPreferences.language;

  void select(AppLanguage language) {
    state = language;
    AppPreferences.setLanguage(language);
  }

  void toggle() {
    final next = state == AppLanguage.english
        ? AppLanguage.khmer
        : AppLanguage.english;
    select(next);
  }
}
