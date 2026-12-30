// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'locale_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the active [AppLanguage] across the application, persisted in
/// [AppPreferences].

@ProviderFor(AppLocale)
final appLocaleProvider = AppLocaleProvider._();

/// Holds the active [AppLanguage] across the application, persisted in
/// [AppPreferences].
final class AppLocaleProvider
    extends $NotifierProvider<AppLocale, AppLanguage> {
  /// Holds the active [AppLanguage] across the application, persisted in
  /// [AppPreferences].
  AppLocaleProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'appLocaleProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$appLocaleHash();

  @$internal
  @override
  AppLocale create() => AppLocale();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppLanguage value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppLanguage>(value),
    );
  }
}

String _$appLocaleHash() => r'035ca0234bfa33bd4966ee5261605d2bde108478';

/// Holds the active [AppLanguage] across the application, persisted in
/// [AppPreferences].

abstract class _$AppLocale extends $Notifier<AppLanguage> {
  AppLanguage build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppLanguage, AppLanguage>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppLanguage, AppLanguage>,
              AppLanguage,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
