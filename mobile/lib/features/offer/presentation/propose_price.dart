import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/messages.dart';
import '../../../core/widgets/price_dialog.dart';
import '../../../l10n/app_localizations.dart';
import 'offers_view_model.dart';

/// Yo'lovchi ham, haydovchi ham taklifni shu yerdan yuboradi. Qarshi tomonning
/// narxi tayyor turadi: rozi bo'lgan odam uni o'zgartirmasdan yuboradi.
Future<void> proposePrice(
  BuildContext context,
  WidgetRef ref, {
  required String tripId,
  required String rideRequestId,
  required int listedPrice,
}) async {
  final price = await askPrice(context, initial: listedPrice);
  if (price == null || !context.mounted) return;
  try {
    await ref
        .read(offersProvider.notifier)
        .propose(
          tripId: tripId,
          rideRequestId: rideRequestId,
          pricePerPerson: price,
        );
    if (context.mounted) {
      showMessage(context, AppLocalizations.of(context).offerSent);
    }
  } on Exception catch (error) {
    if (context.mounted) showError(context, error);
  }
}
