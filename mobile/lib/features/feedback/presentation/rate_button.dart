import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/button_styles.dart';
import '../../../core/widgets/messages.dart';
import '../../../l10n/app_localizations.dart';
import 'feedback_view_models.dart';
import 'rate_dialog.dart';

/// Tugagan safar kartasida: baholash tugmasi yoki qo'yilgan ball.
class RateButton extends ConsumerWidget {
  const RateButton({required this.bookingId, super.key});

  final String bookingId;

  Future<void> _rate(BuildContext context, WidgetRef ref) async {
    final ratings = ref.read(givenRatingsProvider.notifier);
    final answer = await askRating(context);
    if (answer == null) return;
    try {
      await ratings.rate(
        bookingId,
        score: answer.score,
        comment: answer.comment,
      );
    } on Exception catch (error) {
      if (context.mounted) showError(context, error);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final given = ref.watch(givenRatingsProvider).value;
    if (given == null) return const SizedBox.shrink();
    final score = given[bookingId];
    return score == null
        ? FilledButton.icon(
            style: ButtonStyles.tonal(context),
            icon: const Icon(Icons.star_outline),
            label: Text(l10n.rate),
            onPressed: () => _rate(context, ref),
          )
        : Text(l10n.yourRating(score), textAlign: TextAlign.center);
  }
}
