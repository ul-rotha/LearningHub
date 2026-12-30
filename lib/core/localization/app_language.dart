import 'package:flutter/material.dart';

/// Supported application languages.
///
/// To add a new language:
/// 1. Add an entry to [AppLanguage].
/// 2. Add the new language parameter to `_t(...)` in `app_strings.dart`.
enum AppLanguage {
  english(
    code: 'en',
    label: 'English',
    shortCode: 'EN',
    fontScale: 1.0,
  ),
  khmer(
    code: 'km',
    label: 'ភាសាខ្មែរ (Khmer)',
    shortCode: 'ខ្មែរ',
    fontScale: 1.12,
  ),
  chinese(
    code: 'zh',
    label: '中文 (Chinese)',
    shortCode: '中文',
    fontScale: 1.08,
  );

  const AppLanguage({
    required this.code,
    required this.label,
    required this.shortCode,
    required this.fontScale,
  });

  final String code;
  final String label;
  final String shortCode;
  final double fontScale;

  Locale get locale => Locale(code);

  static AppLanguage fromCode(String code) {
    for (final lang in AppLanguage.values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.english;
  }
}
