import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../l10n/app_localizations.dart';
import '../../feedback/presentation/rating_text.dart';
import '../../offer/presentation/propose_price.dart';
import '../domain/passenger_match.dart';
import 'trip_view_models.dart';

/// Safar yo'lidagi yo'lovchilar.
class PassengersScreen extends ConsumerWidget {
  const PassengersScreen({required this.tripId, super.key});

  final String tripId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final passengers = passengersProvider(tripId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.matchingPassengers)),
      body: AsyncView(
        value: ref.watch(passengers),
        onRetry: () => ref.invalidate(passengers),
        builder: (found) => RefreshableList(
          emptyText: l10n.noPassengers,
          onRefresh: () => ref.refresh(passengers.future),
          children: [
            for (final match in found)
              _PassengerCard(tripId: tripId, match: match),
          ],
        ),
      ),
    );
  }
}

class _PassengerCard extends ConsumerWidget {
  const _PassengerCard({required this.tripId, required this.match});

  final String tripId;
  final PassengerMatch match;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final extra = match.extraDistanceMeters;
    return Card(
      child: ListTile(
        isThreeLine: true,
        title: Text(
          '${match.passengerName} · ${formatPrice(l10n, match.pricePerPerson)}',
        ),
        subtitle: Text(
          '${ratingText(l10n, match.passengerRating)} · '
          '${l10n.peopleCount(match.partySize)} · '
          '${formatTime(match.pickupAt)}\n'
          '${extra == null ? l10n.extraDistanceUnknown : l10n.extraDistance(extra / 1000)}',
        ),
        trailing: const Icon(Icons.local_offer),
        onTap: () => proposePrice(
          context,
          ref,
          tripId: tripId,
          rideRequestId: match.rideRequestId,
          listedPrice: match.pricePerPerson,
        ),
      ),
    );
  }
}
