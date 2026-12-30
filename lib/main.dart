import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

import 'core/localization/app_language.dart';
import 'core/localization/locale_provider.dart';
import 'core/platform/window_setup.dart';
import 'core/router/app_router.dart';
import 'core/storage/app_preferences.dart';
import 'core/theme/pos_theme.dart';
import 'core/theme/theme_provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppPreferences.init();
  usePathUrlStrategy();
  await initializeWindow();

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
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(language.fontScale)),
          child: child ?? const SizedBox.shrink(),
        );
      },
      routerConfig: appRouter,
    );
  }
}
