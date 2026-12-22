import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/session/session_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/driver/presentation/driver_screen.dart';
import '../features/profile/presentation/profile_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const profile = '/';
  static const driver = '/driver';
}

final routerProvider = Provider<GoRouter>((ref) {
  final sessionChanged = ValueNotifier(0);
  ref.listen(sessionProvider, (_, _) => sessionChanged.value++);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: sessionChanged,
    redirect: (_, state) =>
        _redirect(ref.read(sessionProvider), state.matchedLocation),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(path: Routes.profile, builder: (_, _) => const ProfileScreen()),
      GoRoute(path: Routes.driver, builder: (_, _) => const DriverScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanged.dispose();
  });
  return router;
});

String? _redirect(AsyncValue<Object?> session, String location) {
  if (session.isLoading) return Routes.splash;
  if (session.value == null) return Routes.login;
  final atEntry = location == Routes.splash || location == Routes.login;
  return atEntry ? Routes.profile : null;
}
