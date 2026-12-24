import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/config.dart';
import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import 'geo_point.dart';

/// Harakatdagi mashina OpenStreetMap ustida: Yandex'ning bepul sharti uni
/// o'z xaritasida chizishga ruxsat bermaydi.
class LiveCarMap extends StatefulWidget {
  const LiveCarMap({required this.car, required this.pickup, super.key});

  final GeoPoint car;
  final GeoPoint pickup;

  @override
  State<LiveCarMap> createState() => _LiveCarMapState();
}

class _LiveCarMapState extends State<LiveCarMap>
    with SingleTickerProviderStateMixin {
  static const _markerSize = 44.0;
  static const _maxZoom = 16.0;
  static const _framePadding = EdgeInsets.all(64);
  static const _moveTime = Duration(seconds: 2);

  final _map = MapController();
  late final _movement = AnimationController(vsync: this, duration: _moveTime)
    ..addListener(_onMoved);
  late LatLngTween _path = LatLngTween(
    begin: _latLng(widget.car),
    end: _latLng(widget.car),
  );

  /// Odam xaritani o'zi sursa, u qaytishni so'ragunicha to'xtaydi.
  bool _following = true;

  LatLng get _car => _path.evaluate(_movement);

  /// Mashina ham, kutilayotgan joy ham doim ko'rinib turadi.
  CameraFit get _frame => CameraFit.coordinates(
    coordinates: [_car, _latLng(widget.pickup)],
    padding: _framePadding,
    maxZoom: _maxZoom,
  );

  @override
  void didUpdateWidget(LiveCarMap old) {
    super.didUpdateWidget(old);
    if (old.car == widget.car) return;
    _path = LatLngTween(begin: _car, end: _latLng(widget.car));
    _movement.forward(from: 0);
  }

  @override
  void dispose() {
    _movement.dispose();
    _map.dispose();
    super.dispose();
  }

  void _onMoved() {
    setState(() {});
    if (_following) _map.fitCamera(_frame);
  }

  void _follow() {
    setState(() => _following = true);
    _map.fitCamera(_frame);
  }

  void _onCameraMoved(MapCamera _, bool byHand) {
    if (byHand && _following) setState(() => _following = false);
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      FlutterMap(
        mapController: _map,
        options: MapOptions(
          initialCameraFit: _frame,
          onPositionChanged: _onCameraMoved,
          interactionOptions: const InteractionOptions(
            flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate: AppConfig.liveMapTilesUrl,
            userAgentPackageName: AppConfig.packageName,
          ),
          MarkerLayer(markers: _markers(Theme.of(context).colorScheme)),
          const _Attribution(),
        ],
      ),
      if (!_following)
        Positioned(
          top: AppSpacing.medium,
          right: AppSpacing.medium,
          child: IconButton.filled(
            tooltip: AppLocalizations.of(context).followCar,
            icon: const Icon(Icons.my_location),
            onPressed: _follow,
          ),
        ),
    ],
  );

  List<Marker> _markers(ColorScheme colors) => [
    Marker(
      point: _latLng(widget.pickup),
      width: _markerSize,
      height: _markerSize,
      alignment: Alignment.topCenter,
      child: Icon(Icons.place, size: _markerSize, color: colors.primary),
    ),
    Marker(
      point: _car,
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
  ];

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
