import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/trip_match.dart';
import 'ride_request_view_models.dart';

/// E'longa mos haydovchilar.
class MatchesScreen extends ConsumerWidget {
  const MatchesScreen({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final matches = matchesProvider(requestId);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.matchingDrivers)),
      body: AsyncView(
        value: ref.watch(matches),
        onRetry: () => ref.invalidate(matches),
        builder: (trips) => RefreshableList(
          emptyText: l10n.noMatches,
          onRefresh: () => ref.refresh(matches.future),
          children: [for (final trip in trips) _MatchCard(match: trip)],
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  const _MatchCard({required this.match});

  final TripMatch match;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Card(
      child: ListTile(
        isThreeLine: true,
        title: Text(
          '${match.driverName} · ${formatPrice(l10n, match.pricePerPerson)}',
        ),
        subtitle: Text(
          '${match.vehicleModel}, ${match.vehicleColor} · '
          '${l10n.seatsCount(match.seats)}\n'
          '${l10n.pickupTime(formatTime(match.pickupAt))}\n'
          '${l10n.walkDistance(match.pickupDistanceMeters, match.dropoffDistanceMeters)}',
        ),
      ),
    );
  }
}
