import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/live/live_channel.dart';
import '../core/live/live_connection.dart';
import '../core/live/live_signal.dart';
import '../core/session/session_controller.dart';
import '../features/booking/presentation/bookings_view_model.dart';
import '../features/driver/presentation/driver_view_model.dart';
import '../features/offer/presentation/offers_view_model.dart';
import '../features/ride_request/presentation/ride_request_view_models.dart';
import '../features/trip/presentation/trip_view_models.dart';
import '../l10n/app_localizations.dart';
import 'signal_routes.dart';

/// Ilova ochiq turganda ro'yxatlarni yangilab, muhim o'zgarishni xabar qiladi.
class LiveUpdates extends ConsumerStatefulWidget {
  const LiveUpdates({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<LiveUpdates> createState() => _LiveUpdatesState();
}

class _LiveUpdatesState extends ConsumerState<LiveUpdates> {
  late final _connection = LiveConnection(
    channel: ref.read(liveChannelProvider),
    session: () => ref.read(sessionProvider.notifier),
    onConnected: _refreshAll,
    onSignal: _onSignal,
  );
  late final AppLifecycleListener _lifecycle;
  bool _signedIn = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => _signedIn ? _connection.open() : null,
      onPause: _connection.close,
    );
    ref.listenManual(
      sessionProvider.select((session) => session.value != null),
      (_, signedIn) {
        _signedIn = signedIn;
        signedIn ? _connection.open() : _connection.close();
      },
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _connection.close();
    super.dispose();
  }

  void _refreshAll() {
    if (!mounted) return;
    ref
      ..invalidate(offersProvider)
      ..invalidate(requestOffersProvider)
      ..invalidate(tripOffersProvider)
      ..invalidate(bookingsProvider)
      ..invalidate(rideRequestsProvider)
      ..invalidate(driverProvider)
      ..invalidate(tripsProvider)
      ..invalidate(matchesProvider)
      ..invalidate(passengersProvider);
  }

  void _onSignal(LiveSignal signal) {
    if (!mounted) return;
    _refreshAll();
    final l10n = AppLocalizations.of(context);
    final text = switch (signal) {
      LiveSignal.offerReceived => l10n.liveOfferReceived,
      LiveSignal.offerAccepted => l10n.liveOfferAccepted,
      LiveSignal.bookingCancelled => l10n.liveBookingCancelled,
      LiveSignal.matchFound => l10n.liveMatchFound,
      LiveSignal.driverDeparted => l10n.liveDriverDeparted,
      LiveSignal.passengerFound => l10n.livePassengerFound,
      LiveSignal.driverRevoked => l10n.liveDriverRevoked,
      LiveSignal.tripCancelled => l10n.liveTripCancelled,
      LiveSignal.rideRequestCancelled => l10n.liveRideRequestCancelled,
      LiveSignal.rideRequestExpiring => l10n.liveRideRequestExpiring,
      LiveSignal.offerClosed ||
      LiveSignal.bookingUpdated ||
      LiveSignal.driverReviewed => null,
    };
    if (text == null) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(text),
          action: SnackBarAction(
            label: l10n.view,
            onPressed: () => openSignal(ref, signal),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
