import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:window_manager/window_manager.dart';

import 'core/layout/keyboard_overlay_viewport.dart';
import 'core/localization/app_language.dart';
import 'core/localization/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/storage/app_preferences.dart';
import 'core/theme/pos_theme.dart';
import 'core/theme/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.init();
  usePathUrlStrategy();

  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    // Default desktop runners show the window on the first frame with a normal
    // size, which would restore an earlier maximize. Maximize just after that.
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 100));
      await windowManager.maximize();
    });
  }

  runApp(const ProviderScope(child: PosEntryApp()));
}

class PosEntryApp extends ConsumerWidget {
  const PosEntryApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeColor = ref.watch(themeColorProvider);
    final language = ref.watch(appLocaleProvider);

    return MaterialApp.router(
      title: 'ANGKORA',
      debugShowCheckedModeBanner: false,
      theme: PosTheme.dataFor(themeColor, language),
      locale: language.locale,
      supportedLocales: [for (final lang in AppLanguage.values) lang.locale],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        return KeyboardOverlayViewport(
          media: media.copyWith(textScaler: TextScaler.linear(language.fontScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: appRouter,
    );
  }
}
