import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/language/language_controller.dart';
import '../l10n/app_localizations.dart';
import 'active_trip_reporter.dart';
import 'live_updates.dart';
import 'push_updates.dart';
import 'router.dart';
import 'theme.dart';

class ByTheWayApp extends ConsumerWidget {
  const ByTheWayApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp.router(
      title: 'ByTheWay',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      locale: ref.watch(languageProvider).locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (_, child) => LiveUpdates(
        child: PushUpdates(child: ActiveTripReporter(child: child!)),
      ),
    );
  }
}
