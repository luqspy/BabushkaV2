import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/location/location_sharer.dart';
import 'core/reminders/reminder_responder.dart';
import 'core/routing/router.dart';
import 'core/settings/settings_controller.dart';
import 'core/theme/app_theme.dart';
import 'l10n/gen/app_localizations.dart';

class BabushkaApp extends ConsumerWidget {
  const BabushkaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(highContrast: settings.highContrast),
      locale: settings.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
      builder: (context, child) {
        // Multiply the OS text scale by the in-app choice, capped so layouts
        // stay usable.
        final media = MediaQuery.of(context);
        final osScale = media.textScaler.scale(1);
        final scale = (osScale * settings.textSize.scale).clamp(1.0, 2.0);
        return MediaQuery(
          data: media.copyWith(textScaler: TextScaler.linear(scale)),
          child: ReminderResponder(child: LocationSharer(child: child!)),
        );
      },
    );
  }
}
