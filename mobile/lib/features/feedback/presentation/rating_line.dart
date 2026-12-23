import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/rating_summary.dart';

/// "★ 4,7 (12) · Cobalt, Oq". Baho bo'lmasa, shu so'z bilan aytiladi.
class RatingLine extends StatelessWidget {
  const RatingLine(this.rating, {this.details = const [], super.key});

  static const _starSize = 16.0;

  final RatingSummary? rating;
  final List<String> details;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Text.rich(
      TextSpan(
        children: [
          if (rating case RatingSummary(:final average, :final count)) ...[
            WidgetSpan(
              alignment: PlaceholderAlignment.middle,
              child: Icon(Icons.star, size: _starSize, color: colors.star),
            ),
            TextSpan(
              text: ' ${NumberFormat('0.0', 'ru').format(average)} ($count)',
              style: theme.textTheme.labelMedium!.copyWith(
                color: colors.onSurface,
              ),
            ),
          ] else
            TextSpan(text: AppLocalizations.of(context).noRating),
          for (final detail in details) TextSpan(text: ' · $detail'),
        ],
      ),
    );
  }
}
