import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'geo_point.dart';
import 'place_names.dart';

/// Nuqtaning odam taniydigan nomi. Koordinata foydalanuvchiga ko'rsatilmaydi.
class PlaceName extends ConsumerWidget {
  const PlaceName(this.point, {this.style, super.key});

  final GeoPoint point;
  final TextStyle? style;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final name = ref.watch(placeNameProvider(point));
    return Text(
      name.isLoading
          ? l10n.placeNameLoading
          : name.value ?? l10n.placeWithoutName,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
