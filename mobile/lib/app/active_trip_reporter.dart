import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/location/location_source.dart';
import '../core/map/geo_point.dart';
import '../core/network/api_exception.dart';
import '../core/session/session_controller.dart';
import '../core/widgets/messages.dart';
import '../features/trip/data/api_trip_repository.dart';
import '../features/trip/domain/trip.dart';
import '../features/trip/presentation/trip_view_models.dart';
import '../l10n/app_localizations.dart';

/// Yo'ldagi safar bor paytda joylashuvni serverga yuboradi. Safar tugasa yoki
/// foydalanuvchi chiqsa, joylashuv darrov o'chadi. Ilova qayta ochilsa, safar
/// davom etayotgani serverdan bilinadi.
class ActiveTripReporter extends ConsumerStatefulWidget {
  const ActiveTripReporter({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ActiveTripReporter> createState() => _ActiveTripReporterState();
}

final _activeTripIdProvider = Provider.autoDispose<String?>((ref) {
  final signedIn = ref.watch(
    sessionProvider.select((session) => session.value != null),
  );
  if (!signedIn) return null;
  final trips = ref.watch(tripsProvider).value ?? const <Trip>[];
  return trips
      .where((trip) => trip.status == TripStatus.active)
      .firstOrNull
      ?.id;
});

class _ActiveTripReporterState extends ConsumerState<ActiveTripReporter> {
  StreamSubscription<GeoPoint>? _positions;
  late final AppLifecycleListener _lifecycle;
  String? _tripId;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_resume()));
    ref.listenManual(
      _activeTripIdProvider,
      (_, tripId) => unawaited(_follow(tripId)),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _stop();
    super.dispose();
  }

  void _stop() {
    unawaited(_positions?.cancel());
    _positions = null;
  }

  Future<void> _follow(String? tripId) async {
    if (tripId == _tripId) return;
    _tripId = tripId;
    _stop();
    if (tripId == null) return;
    final allowed = await ref.read(locationSourceProvider).ensureAllowed();
    if (!mounted || tripId != _tripId) return;
    if (allowed) {
      _watch(tripId);
    } else {
      showMessage(context, AppLocalizations.of(context).locationRequired);
    }
  }

  /// Haydovchi GPS'ni sozlamadan yoqib qaytganda davom etadi. Bu yerda ruxsat
  /// so'ralmaydi: so'rov oynasining yopilishi ham "qaytish" hisoblanadi.
  Future<void> _resume() async {
    final tripId = _tripId;
    if (tripId == null || _positions != null) return;
    final allowed = await ref.read(locationSourceProvider).isAllowed();
    if (allowed && mounted && tripId == _tripId) _watch(tripId);
  }

  void _watch(String tripId) {
    _stop();
    final l10n = AppLocalizations.of(context);
    _positions = ref
        .read(locationSourceProvider)
        .watch(
          notificationTitle: l10n.trackingTitle,
          notificationText: l10n.trackingText,
        )
        .listen(
          (point) => unawaited(_send(tripId, point)),
          onError: (_) => _onSignalLost(),
        );
  }

  void _onSignalLost() {
    _stop();
    if (mounted) {
      showMessage(context, AppLocalizations.of(context).locationRequired);
    }
  }

  /// Yetmagan nuqta qayta yuborilmaydi: keyingisi yangiroq bo'ladi.
  Future<void> _send(String tripId, GeoPoint point) async {
    if (_sending) return;
    _sending = true;
    try {
      await ref.read(tripRepositoryProvider).reportLocation(tripId, point);
    } on ApiException catch (error) {
      if (error.code == 'TRIP_NOT_STARTED' && mounted) {
        ref.invalidate(tripsProvider);
      }
    } finally {
      _sending = false;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
