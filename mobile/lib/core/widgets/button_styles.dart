import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';

/// Temadagi asosiy tugmadan farq qiladigan ko'rinishlar.
abstract final class ButtonStyles {
  /// Ikkinchi darajali, lekin ko'zga tashlanadigan amal.
  static ButtonStyle tonal(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FilledButton.styleFrom(
      backgroundColor: colors.primaryContainer,
      foregroundColor: colors.onPrimaryContainer,
    );
  }

  /// Qaytarib bo'lmaydigan yoki rad etuvchi amal.
  static ButtonStyle danger(BuildContext context) => TextButton.styleFrom(
    foregroundColor: Theme.of(context).colorScheme.error,
  );

  /// Karta ichida yonma-yon turadigan tugma.
  static ButtonStyle compact(BuildContext context) => FilledButton.styleFrom(
    minimumSize: const Size(0, 48),
    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.medium),
    textStyle: Theme.of(context).textTheme.labelMedium,
  );
}
