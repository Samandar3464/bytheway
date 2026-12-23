import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/photo/user_avatar.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/button_row.dart';
import '../../../core/widgets/button_styles.dart';
import '../../../core/widgets/formats.dart';
import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_sheet.dart';
import '../../../core/widgets/price_tag.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../core/widgets/status_badge.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/offer.dart';
import 'negotiations_tab.dart';
import 'offers_view_model.dart';

class OfferList extends ConsumerWidget {
  const OfferList({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => AsyncView(
    value: ref.watch(offersProvider),
    onRetry: () => ref.invalidate(offersProvider),
    builder: (offers) => RefreshableList(
      empty: StateMessage(
        icon: Icons.handshake_outlined,
        title: AppLocalizations.of(context).noOffers,
        hint: AppLocalizations.of(context).pullToRefresh,
      ),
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
    final pending = offer.status == OfferStatus.pending;
    return AppCard(
      faded: !pending && offer.status != OfferStatus.accepted,
      children: [
        CardHeader(
          leading: UserAvatar(
            name: offer.counterpartName,
            photoId: offer.counterpartPhotoId,
          ),
          title: offer.counterpartName,
          price: PriceTag(offer.pricePerPerson, active: pending),
          details: [
            Text(
              '$role · ${l10n.peopleCount(offer.partySize)} · '
              '${formatTime(offer.pickupAt)}',
            ),
          ],
        ),
        Align(alignment: Alignment.centerLeft, child: _statusBadge(l10n)),
        if (pending) _OfferActions(offer: offer),
      ],
    );
  }

  StatusBadge _statusBadge(AppLocalizations l10n) {
    final (text, tone, icon) = switch (offer.status) {
      OfferStatus.pending when offer.proposedByMe => (
        l10n.offerAwaitsThem(formatTime(offer.expiresAt)),
        StatusTone.neutral,
        Icons.hourglass_top,
      ),
      OfferStatus.pending => (
        l10n.offerAwaitsYou(formatTime(offer.expiresAt)),
        StatusTone.waiting,
        Icons.schedule,
      ),
      OfferStatus.accepted => (
        l10n.offerAccepted,
        StatusTone.success,
        Icons.check,
      ),
      OfferStatus.rejected => (
        l10n.offerRejected,
        StatusTone.error,
        Icons.close,
      ),
      OfferStatus.countered => (
        l10n.offerCountered,
        StatusTone.neutral,
        Icons.swap_horiz,
      ),
      OfferStatus.expired => (
        l10n.requestExpired,
        StatusTone.neutral,
        Icons.event_busy,
      ),
      OfferStatus.cancelled => (l10n.cancelled, StatusTone.error, Icons.close),
    };
    return StatusBadge(text, tone: tone, icon: icon);
  }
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
    // Ro'yxat yangilansa bu vidjet yo'qoladi, varaq holati esa qoladi.
    final tab = ref.read(negotiationsTabProvider.notifier);
    if (await _run(() => _offers.accept(widget.offer.id))) {
      tab.show(NegotiationsTab.bookings);
    }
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
    final compact = ButtonStyles.compact(context);
    final danger = ButtonStyles.danger(context).merge(compact);
    if (widget.offer.proposedByMe) {
      return CardFooter(
        children: [
          OutlinedButton(
            style: danger,
            onPressed: _busy ? null : () => _run(() => _offers.withdraw(id)),
            child: Text(l10n.cancel),
          ),
        ],
      );
    }
    // Uchta tugma tor ekranda bir qatorga sig'maydi, asosiysi alohida turadi.
    return CardFooter(
      children: [
        ButtonRow(
          children: [
            OutlinedButton(
              style: danger,
              onPressed: _busy ? null : () => _run(() => _offers.reject(id)),
              child: Text(l10n.reject),
            ),
            FilledButton(
              style: ButtonStyles.tonal(context).merge(compact),
              onPressed: _busy ? null : _counter,
              child: Text(l10n.ownPrice),
            ),
          ],
        ),
        FilledButton(
          onPressed: _busy ? null : _accept,
          child: Text(l10n.accept),
        ),
      ],
    );
  }
}
