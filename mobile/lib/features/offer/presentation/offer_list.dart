import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_dialog.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/offer.dart';
import 'offers_view_model.dart';

class OfferList extends ConsumerWidget {
  const OfferList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(offersProvider),
    onRetry: () => ref.invalidate(offersProvider),
    builder: (offers) => RefreshableList(
      emptyText: AppLocalizations.of(context).noOffers,
      onRefresh: () => ref.refresh(offersProvider.future),
      children: [for (final offer in offers) _OfferCard(offer: offer)],
    ),
  );
}

class _OfferCard extends StatelessWidget {
  const _OfferCard({required this.offer});

  final Offer offer;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final role = offer.iAmDriver ? l10n.passenger : l10n.driver;
    return Card(
      child: Column(
        children: [
          ListTile(
            isThreeLine: true,
            title: Text(
              '${offer.counterpartName} · '
              '${formatPrice(l10n, offer.pricePerPerson)}',
            ),
            subtitle: Text(
              '$role · ${l10n.peopleCount(offer.partySize)} · '
              '${formatTime(offer.pickupAt)}\n'
              '${_statusText(l10n)}',
            ),
          ),
          if (offer.status == OfferStatus.pending) _OfferActions(offer: offer),
        ],
      ),
    );
  }

  String _statusText(AppLocalizations l10n) => switch (offer.status) {
    OfferStatus.pending when offer.proposedByMe => l10n.offerAwaitsThem(
      formatTime(offer.expiresAt),
    ),
    OfferStatus.pending => l10n.offerAwaitsYou(formatTime(offer.expiresAt)),
    OfferStatus.accepted => l10n.offerAccepted,
    OfferStatus.rejected => l10n.offerRejected,
    OfferStatus.countered => l10n.offerCountered,
    OfferStatus.expired => l10n.requestExpired,
    OfferStatus.cancelled => l10n.cancelled,
  };
}

class _OfferActions extends ConsumerStatefulWidget {
  const _OfferActions({required this.offer});

  final Offer offer;

  @override
  ConsumerState<_OfferActions> createState() => _OfferActionsState();
}

class _OfferActionsState extends ConsumerState<_OfferActions> {
  bool _busy = false;

  OffersViewModel get _offers => ref.read(offersProvider.notifier);

  Future<bool> _run(Future<void> Function() action) async {
    setState(() => _busy = true);
    try {
      await action();
      return true;
    } on Exception catch (error) {
      if (mounted) showError(context, error);
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _accept() async {
    // Ro'yxat yangilansa bu vidjet yo'qoladi, bo'lim boshqaruvi esa qoladi.
    final tabs = DefaultTabController.of(context);
    if (await _run(() => _offers.accept(widget.offer.id))) tabs.animateTo(1);
  }

  Future<void> _counter() async {
    final offer = widget.offer;
    final price = await askPrice(context, initial: offer.pricePerPerson);
    if (price == null || !mounted) return;
    await _run(() => _offers.counter(offer.id, price));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final id = widget.offer.id;
    final actions = widget.offer.proposedByMe
        ? [
            TextButton(
              onPressed: _busy ? null : () => _run(() => _offers.withdraw(id)),
              child: Text(l10n.cancel),
            ),
          ]
        : [
            TextButton(
              onPressed: _busy ? null : () => _run(() => _offers.reject(id)),
              child: Text(l10n.reject),
            ),
            TextButton(
              onPressed: _busy ? null : _counter,
              child: Text(l10n.ownPrice),
            ),
            TextButton(
              onPressed: _busy ? null : _accept,
              child: Text(l10n.accept),
            ),
          ];
    return Padding(
      padding: const EdgeInsets.only(
        right: AppSpacing.small,
        bottom: AppSpacing.small,
      ),
      child: OverflowBar(alignment: MainAxisAlignment.end, children: actions),
    );
  }
}
