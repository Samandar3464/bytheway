import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'geo_point.dart';
import 'point_picker_screen.dart';

/// Nuqtani xaritadan tanlaydigan forma maydoni.
class PointField extends StatelessWidget {
  const PointField({
    required this.label,
    required this.value,
    required this.mapCenter,
    required this.onChanged,
    this.startsAtMyLocation = false,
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormField<GeoPoint>(
      key: ValueKey(value),
      initialValue: value,
      validator: (point) => point == null ? l10n.pointRequired : null,
      builder: (field) => InkWell(
        onTap: () => _pick(context),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: label,
            errorText: field.errorText,
            prefixIcon: const Icon(Icons.place_outlined),
          ),
          child: Text(_text(l10n)),
        ),
      ),
    );
  }

  String _text(AppLocalizations l10n) {
    final point = value;
    if (point == null) return l10n.pointNotChosen;
    return '${point.lat.toStringAsFixed(4)}, ${point.lon.toStringAsFixed(4)}';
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
