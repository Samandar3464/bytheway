import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import 'formats.dart';

/// Kishi boshiga narx. Faqat hali dolzarb narx rang bilan ajratiladi.
class PriceTag extends StatelessWidget {
  const PriceTag(this.sum, {this.active = true, super.key});

  final int sum;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.tiny,
      ),
      decoration: BoxDecoration(
        color: active ? colors.price : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(AppRadius.badge),
      ),
      child: Text(
        formatPrice(AppLocalizations.of(context), sum),
        style: theme.textTheme.titleLarge!.copyWith(
          color: active ? colors.onPrice : colors.onSurface,
        ),
      ),
    );
  }
}
