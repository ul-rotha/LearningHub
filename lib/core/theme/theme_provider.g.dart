// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'theme_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Holds the active [AppThemeColor] across the application, persisted in
/// [AppPreferences].

@ProviderFor(ThemeColor)
final themeColorProvider = ThemeColorProvider._();

/// Holds the active [AppThemeColor] across the application, persisted in
/// [AppPreferences].
final class ThemeColorProvider
    extends $NotifierProvider<ThemeColor, AppThemeColor> {
  /// Holds the active [AppThemeColor] across the application, persisted in
  /// [AppPreferences].
  ThemeColorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'themeColorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$themeColorHash();

  @$internal
  @override
  ThemeColor create() => ThemeColor();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppThemeColor value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppThemeColor>(value),
    );
  }
}

String _$themeColorHash() => r'7b7c7014cbad5ba373a1809c75640554276762ef';

/// Holds the active [AppThemeColor] across the application, persisted in
/// [AppPreferences].

abstract class _$ThemeColor extends $Notifier<AppThemeColor> {
  AppThemeColor build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AppThemeColor, AppThemeColor>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AppThemeColor, AppThemeColor>,
              AppThemeColor,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
