import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/config.dart';
import '../../app/theme.dart';
import 'geo_point.dart';

/// Harakatdagi mashina OpenStreetMap ustida: Yandex'ning bepul sharti uni
/// o'z xaritasida chizishga ruxsat bermaydi.
class LiveCarMap extends StatelessWidget {
  const LiveCarMap({required this.car, required this.pickup, super.key});

  static const _markerSize = 44.0;
  static const _maxInitialZoom = 16.0;
  static const _framePadding = EdgeInsets.all(64);

  final GeoPoint car;
  final GeoPoint pickup;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return FlutterMap(
      options: MapOptions(
        // Faqat ochilganda: keyin xaritani odamning o'zi suradi.
        initialCameraFit: CameraFit.coordinates(
          coordinates: [_latLng(car), _latLng(pickup)],
          padding: _framePadding,
          maxZoom: _maxInitialZoom,
        ),
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: AppConfig.liveMapTilesUrl,
          userAgentPackageName: AppConfig.packageName,
        ),
        MarkerLayer(
          markers: [
            Marker(
              point: _latLng(pickup),
              width: _markerSize,
              height: _markerSize,
              alignment: Alignment.topCenter,
              child: Icon(
                Icons.place,
                size: _markerSize,
                color: colors.primary,
              ),
            ),
            Marker(
              point: _latLng(car),
              width: _markerSize,
              height: _markerSize,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.card, width: 3),
                ),
                child: Icon(Icons.directions_car, color: colors.onPrimary),
              ),
            ),
          ],
        ),
        const _Attribution(),
      ],
    );
  }

  static LatLng _latLng(GeoPoint point) => LatLng(point.lat, point.lon);
}

/// OpenStreetMap litsenziyasi manbani xarita ustida doim ko'rsatishni so'raydi.
class _Attribution extends StatelessWidget {
  const _Attribution();

  static final _copyright = Uri.parse(
    'https://www.openstreetmap.org/copyright',
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: Alignment.bottomRight,
      child: Material(
        color: theme.colorScheme.card,
        child: InkWell(
          onTap: () => launchUrl(_copyright),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.tiny),
            child: Text(
              '© OpenStreetMap contributors',
              style: theme.textTheme.labelSmall,
            ),
          ),
        ),
      ),
    );
  }
}
