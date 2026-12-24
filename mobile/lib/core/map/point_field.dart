import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/labeled_field.dart';
import 'geo_point.dart';
import 'place_name.dart';
import 'point_picker_screen.dart';

/// Nuqtani xaritadan tanlaydigan forma maydoni.
class PointField extends StatelessWidget {
  const PointField({
    required this.label,
    required this.value,
    required this.mapCenter,
    required this.onChanged,
    this.startsAtMyLocation = false,
    this.isDestination = false,
    super.key,
  });

  final String label;
  final GeoPoint? value;

  /// Nuqta hali tanlanmagan bo'lsa, xarita shu joydan ochiladi.
  final GeoPoint mapCenter;
  final ValueChanged<GeoPoint> onChanged;

  /// Nuqta tanlanmagan va joylashuvga ruxsat bor bo'lsa, xarita turgan joyga
  /// o'zi suriladi.
  final bool startsAtMyLocation;

  /// Ikki nuqta yonma-yon turadi, manzil belgisi rangi bilan ajraladi.
  final bool isDestination;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return FormField<GeoPoint>(
      key: ValueKey(value),
      initialValue: value,
      validator: (point) => point == null ? l10n.pointRequired : null,
      builder: (field) => InkWell(
        onTap: () => _pick(context),
        child: LabeledField(
          label: label,
          child: InputDecorator(
            decoration: InputDecoration(
              errorText: field.errorText,
              prefixIcon: Icon(
                Icons.place_outlined,
                color: isDestination ? colors.star : colors.primary,
              ),
            ),
            child: switch (value) {
              null => Text(
                l10n.pointNotChosen,
                style: theme.textTheme.bodyLarge!.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              final point => PlaceName(point, style: theme.textTheme.bodyLarge),
            },
          ),
        ),
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final point = await PointPickerScreen.open(
      context,
      title: label,
      initial: value ?? mapCenter,
      startsAtMyLocation: startsAtMyLocation && value == null,
    );
    if (point != null) onChanged(point);
  }
}
