import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/role/role_controller.dart';
import '../core/session/session_controller.dart';
import '../features/auth/presentation/login_screen.dart';
import '../features/driver/presentation/driver_screen.dart';
import '../features/home/presentation/home_shell.dart';
import '../features/offer/presentation/negotiations_screen.dart';
import '../features/profile/domain/profile.dart';
import '../features/profile/presentation/edit_profile_screen.dart';
import '../features/profile/presentation/profile_screen.dart';
import '../features/profile/presentation/profile_view_model.dart';
import '../features/profile/presentation/registration_screen.dart';
import '../features/ride_request/presentation/ride_request_screen.dart';
import '../features/ride_request/presentation/ride_request_form_screen.dart';
import '../features/ride_request/domain/saved_request.dart';
import '../features/ride_request/presentation/ride_requests_screen.dart';
import '../features/ride_request/presentation/saved_requests_screen.dart';
import '../features/trip/domain/saved_route.dart';
import '../features/trip/presentation/passengers_screen.dart';
import '../features/trip/presentation/saved_routes_screen.dart';
import '../features/trip/presentation/trip_form_screen.dart';
import '../features/trip/presentation/trip_screen.dart';
import '../features/trip/presentation/trips_screen.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const login = '/login';
  static const registration = '/registration';
  static const rideRequests = '/';
  static const newRideRequest = '/ride-requests/new';
  static const savedRequests = '/saved-requests';
  static const trips = '/trips';
  static const newTrip = '/trips/new';
  static const savedRoutes = '/saved-routes';
  static const negotiations = '/negotiations';
  static const profile = '/profile';
  static const editProfile = '/profile/edit';
  static const driver = '/driver';

  static String trip(String tripId) => '/trips/$tripId';

  static String passengers(String tripId) => '/trips/$tripId/passengers';

  static String rideRequest(String requestId) => '/ride-requests/$requestId';
}

/// Kirilmagan paytda profil so'ralmaydi.
final _accountProvider = Provider<AsyncValue<Profile>>((ref) {
  final signedIn = ref.watch(
    sessionProvider.select((session) => session.value != null),
  );
  return signedIn ? ref.watch(profileProvider) : const AsyncLoading();
});

final routerProvider = Provider<GoRouter>((ref) {
  final accountChanged = ValueNotifier(0);
  ref
    ..listen(sessionProvider, (_, _) => accountChanged.value++)
    ..listen(_accountProvider, (_, _) => accountChanged.value++)
    ..listen(roleProvider, (_, _) => accountChanged.value++);

  final router = GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: accountChanged,
    redirect: (_, state) => _redirect(
      ref.read(sessionProvider),
      ref.read(_accountProvider),
      ref.read(roleProvider),
      state.matchedLocation,
    ),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginScreen()),
      GoRoute(
        path: Routes.registration,
        builder: (_, _) => const RegistrationScreen(),
      ),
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
        builder: (_, state) =>
            RideRequestFormScreen(template: state.extra as SavedRequest?),
      ),
      GoRoute(
        path: Routes.rideRequest(':requestId'),
        builder: (_, state) =>
            RideRequestScreen(requestId: state.pathParameters['requestId']!),
      ),
      GoRoute(
        path: Routes.newTrip,
        builder: (_, state) =>
            TripFormScreen(template: state.extra as SavedRoute?),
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
      GoRoute(
        path: Routes.savedRequests,
        builder: (_, _) => const SavedRequestsScreen(),
      ),
      GoRoute(
        path: Routes.savedRoutes,
        builder: (_, _) => const SavedRoutesScreen(),
      ),
      GoRoute(
        path: Routes.editProfile,
        builder: (_, _) => const EditProfileScreen(),
      ),
      GoRoute(path: Routes.driver, builder: (_, _) => const DriverScreen()),
    ],
  );
  ref.onDispose(() {
    router.dispose();
    accountChanged.dispose();
  });
  return router;
});

StatefulShellBranch _tab(String path, Widget screen) => StatefulShellBranch(
  routes: [GoRoute(path: path, builder: (_, _) => screen)],
);

String? _redirect(
  AsyncValue<Object?> session,
  AsyncValue<Profile> profile,
  Role role,
  String location,
) {
  if (session.isLoading) return Routes.splash;
  if (session.value == null) return Routes.login;
  // Yangi odamga bosh sahifa lip etib ko'rinmasin, profil shu yerda kutiladi.
  // Ilova qayta ochilganda esa kutilmaydi: internet bo'lmasligi mumkin.
  if (location == Routes.login && profile.isLoading) return null;
  final account = profile.value;
  if (account != null && !account.isRegistered) return Routes.registration;
  final atEntry =
      location == Routes.splash ||
      location == Routes.login ||
      location == Routes.registration;
  // Boshqa rolning bosh sahifasi ochiq qolmasin.
  final isHome = location == Routes.rideRequests || location == Routes.trips;
  if (!atEntry && !isHome) return null;
  final home = switch (role) {
    Role.passenger => Routes.rideRequests,
    Role.driver => Routes.trips,
  };
  return location == home ? null : home;
}
