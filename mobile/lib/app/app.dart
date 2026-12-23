import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/profile/domain/profile.dart';
import '../features/profile/presentation/profile_view_model.dart';
import '../core/session/session_controller.dart';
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
      locale: _localeOf(ref),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      builder: (_, child) => LiveUpdates(
        child: PushUpdates(child: ActiveTripReporter(child: child!)),
      ),
    );
  }

  /// Kirgan foydalanuvchida profil tili, boshqalarda telefon tili ishlatiladi.
  Locale? _localeOf(WidgetRef ref) {
    final signedIn = ref.watch(sessionProvider).value != null;
    if (!signedIn) return null;
    final language = ref.watch(
      profileProvider.select((profile) => profile.value?.language),
    );
    return switch (language) {
      ProfileLanguage.uz => const Locale('uz'),
      ProfileLanguage.ru => const Locale('ru'),
      null => null,
    };
  }
}
