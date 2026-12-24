import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import 'geo_point.dart';
import 'place_name.dart';

/// Yo'nalishning bir uchi: belgi va joy nomi. Ranglar xaritadagi belgilar
/// bilan bir xil.
class PlaceLine extends StatelessWidget {
  const PlaceLine(this.point, {this.isDestination = false, super.key});

  final GeoPoint point;
  final bool isDestination;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Row(
      spacing: AppSpacing.small,
      children: [
        Icon(
          isDestination ? Icons.place : Icons.trip_origin,
          size: 18,
          color: isDestination ? colors.star : colors.primary,
        ),
        Expanded(child: PlaceName(point)),
      ],
    );
  }
}
