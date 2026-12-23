import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/router.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import '../../offer/domain/offer.dart';
import '../../offer/presentation/negotiations_tab.dart';
import '../../offer/presentation/offer_card.dart';
import '../../offer/presentation/offers_view_model.dart';
import '../domain/ride_request.dart';
import 'match_card.dart';
import 'ride_request_view_models.dart';

/// Yo'lovchining bitta e'loni: javob kutayotgan takliflar va mos haydovchilar.
/// Kelishilgan e'londa faqat qabul qilingan taklif turadi.
class RideRequestScreen extends ConsumerWidget {
  const RideRequestScreen({required this.requestId, super.key});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Hozirgina ochilgan e'lon ro'yxatga tushib ulgurmagan bo'lishi mumkin.
    final requests = ref.watch(rideRequestsProvider).value ?? const [];
    final matched = requests.any(
      (request) =>
          request.id == requestId &&
          request.status == RideRequestStatus.matched,
    );
    return Scaffold(
      appBar: AppBar(title: Text(AppLocalizations.of(context).myRequest)),
      body: matched
          ? _AcceptedOffer(requestId: requestId)
          : _OffersAndMatches(requestId: requestId),
    );
  }
}

class _OffersAndMatches extends ConsumerWidget {
  const _OffersAndMatches({required this.requestId});

  final String requestId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final offersOfRequest = requestOffersProvider(requestId);
    final matchesOfRequest = matchesProvider(requestId);
    final matches = ref.watch(matchesOfRequest);
    return AsyncView(
      value: ref.watch(offersOfRequest),
      onRetry: () => ref.invalidate(offersOfRequest),
      builder: (offers) => AsyncView(
        value: matches,
        onRetry: () => ref.invalidate(matchesOfRequest),
        builder: (trips) {
          final pending = offers.where(
            (offer) => offer.status == OfferStatus.pending,
          );
          return RefreshableList(
            empty: StateMessage(
              icon: Icons.search_off,
              title: l10n.noMatches,
              hint: l10n.pullToRefresh,
            ),
            onRefresh: () => Future.wait([
              ref.refresh(offersOfRequest.future),
              ref.refresh(matchesOfRequest.future),
            ]),
            children: [
              if (pending.isNotEmpty) _SectionTitle(l10n.offers),
              for (final offer in pending) OfferCard(offer: offer),
              if (trips.isNotEmpty) _SectionTitle(l10n.matchingDrivers),
              for (final trip in trips)
                MatchCard(requestId: requestId, match: trip),
            ],
          );
        },
      ),
    );
  }
}

class _AcceptedOffer extends ConsumerWidget {
  const _AcceptedOffer({required this.requestId});

  final String requestId;

  void _openBookings(BuildContext context, WidgetRef ref) {
    ref.read(negotiationsTabProvider.notifier).show(NegotiationsTab.bookings);
    context.go(Routes.negotiations);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final offersOfRequest = requestOffersProvider(requestId);
    return AsyncView(
      value: ref.watch(offersOfRequest),
      onRetry: () => ref.invalidate(offersOfRequest),
      builder: (offers) {
        final accepted = offers.where(
          (offer) => offer.status == OfferStatus.accepted,
        );
        return RefreshableList(
          empty: StateMessage(
            icon: Icons.handshake_outlined,
            title: l10n.noOffers,
          ),
          onRefresh: () => ref.refresh(offersOfRequest.future),
          children: [
            for (final offer in accepted) ...[
              OfferCard(offer: offer),
              FilledButton(
                onPressed: () => _openBookings(context, ref),
                child: Text(l10n.openBooking),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) =>
      Text(text, style: Theme.of(context).textTheme.titleMedium);
}
