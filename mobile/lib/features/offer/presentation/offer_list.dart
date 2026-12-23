import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/async_view.dart';
import '../../../core/widgets/refreshable_list.dart';
import '../../../core/widgets/state_message.dart';
import '../../../l10n/app_localizations.dart';
import 'offer_card.dart';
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
      children: [for (final offer in offers) OfferCard(offer: offer)],
    ),
  );
}
