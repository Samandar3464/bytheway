import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/session/session_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/driver/presentation/driver_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/offer/presentation/negotiations_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/ride_request/presentation/matches_screen.dart';
import '../features/ride_request/presentation/ride_request_form_screen.dart';
import '../features/ride_request/presentation/ride_requests_screen.dart';
import '../features/trip/presentation/passengers_screen.dart';
import '../features/trip/presentation/trip_form_screen.dart';
import '../features/trip/presentation/trip_screen.dart';
import '../features/trip/presentation/trips_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const rideRequests = '/';
  static const newRideRequest = '/ride-requests/new';
  static const trips = '/trips';
  static const newTrip = '/trips/new';
  static const negotiations = '/negotiations';
  static const profile = '/profile';
  static const driver = '/driver';

  static String trip(String tripId) => '/trips/$tripId';

  static String passengers(String tripId) => '/trips/$tripId/passengers';

  static String matches(String requestId) =>
      '/ride-requests/$requestId/matches';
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
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => HomeShell(shell: shell),
        branches: [
          _tab(Routes.rideRequests, const RideRequestsScreen()),
          _tab(Routes.trips, const TripsScreen()),
          _tab(Routes.negotiations, const NegotiationsScreen()),
          _tab(Routes.profile, const ProfileScreen()),
        ],
      ),
      GoRoute(
        path: Routes.newRideRequest,
        builder: (_, _) => const RideRequestFormScreen(),
      ),
      GoRoute(
        path: Routes.matches(':requestId'),
        builder: (_, state) =>
            MatchesScreen(requestId: state.pathParameters['requestId']!),
      ),
      GoRoute(
        path: Routes.newTrip,
        builder: (_, _) => const TripFormScreen(),
      ), // '/trips/:tripId' dan oldin
      GoRoute(
        path: Routes.trip(':tripId'),
        builder: (_, state) =>
            TripScreen(tripId: state.pathParameters['tripId']!),
      ),
      GoRoute(
        path: Routes.passengers(':tripId'),
        builder: (_, state) =>
            PassengersScreen(tripId: state.pathParameters['tripId']!),
      ),
      GoRoute(path: Routes.driver, builder: (_, _) => const DriverScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    sessionChanged.dispose();
  });
  return router;
});

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);

String? _redirect(AsyncValue<Object?> session, String location) {
  if (session.isLoading) return Routes.splash;
  if (session.value == null) return Routes.login;
  final atEntry = location == Routes.splash || location == Routes.login;
  return atEntry ? Routes.rideRequests : null;
}
