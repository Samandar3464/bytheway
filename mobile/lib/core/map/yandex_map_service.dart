import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:yandex_maps_mapkit/init.dart' as yandex;
import 'package:yandex_maps_mapkit/mapkit.dart' as yandex;
import 'package:yandex_maps_mapkit/mapkit_factory.dart' as yandex;
import 'package:yandex_maps_mapkit/ui_view.dart' as yandex;
import 'package:yandex_maps_mapkit/yandex_map.dart' as yandex;

import '../../app/config.dart';
import '../../app/theme.dart';
import 'geo_point.dart';
import 'map_camera.dart';
import 'map_service.dart';
import 'map_viewport.dart';

class YandexMapService implements MapService {
  const YandexMapService();

  @override
  Widget centerPicker({
    required GeoPoint initial,
    required MapCamera camera,
    required ValueChanged<GeoPoint> onCenterChanged,
  }) => _YandexCenterPicker(
    initial: initial,
    camera: camera,
    onCenterChanged: onCenterChanged,
  );

  @override
  Widget ridePoints({required GeoPoint pickup, required GeoPoint dropoff}) =>
      _YandexRidePoints(pickup: pickup, dropoff: dropoff);
}

yandex.Point _toYandex(GeoPoint point) =>
    yandex.Point(latitude: point.lat, longitude: point.lon);

yandex.CameraPosition _positionAt(GeoPoint point, double zoom) =>
    yandex.CameraPosition(_toYandex(point), zoom: zoom, azimuth: 0, tilt: 0);

/// MapKit'ni ishga tushiradi va ilova yopilganda to'xtatadi.
class _YandexMapView extends StatefulWidget {
  const _YandexMapView({required this.onCreated});

  final ValueChanged<yandex.Map> onCreated;

  @override
  State<_YandexMapView> createState() => _YandexMapViewState();
}

class _YandexMapViewState extends State<_YandexMapView> {
  /// Kalit faqat xarita ochilganda ishlatiladi: bepul kunlik chegara xaritani
  /// ochgan foydalanuvchilar bo'yicha hisoblanadi.
  late final Future<void> _ready = yandex.initMapkit(
    apiKey: AppConfig.mapkitApiKey,
  );
  late final AppLifecycleListener _lifecycle;
  bool _created = false;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _start, onInactive: _stop);
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _stop();
    super.dispose();
  }

  void _start() {
    if (!_created || _started) return;
    yandex.mapkit.onStart();
    _started = true;
  }

  void _stop() {
    if (!_started) return;
    yandex.mapkit.onStop();
    _started = false;
  }

  void _onMapCreated(yandex.MapWindow window) {
    if (!mounted) return;
    _created = true;
    _start();
    window.map.nightModeEnabled =
        Theme.of(context).brightness == Brightness.dark;
    widget.onCreated(window.map);
  }

  @override
  Widget build(BuildContext context) => FutureBuilder(
    future: _ready,
    builder: (context, snapshot) =>
        snapshot.connectionState == ConnectionState.done
        ? yandex.YandexMap(onMapCreated: _onMapCreated)
        : const Center(child: CircularProgressIndicator()),
  );
}

class _YandexCenterPicker extends StatefulWidget {
  const _YandexCenterPicker({
    required this.initial,
    required this.camera,
    required this.onCenterChanged,
  });

  final GeoPoint initial;
  final MapCamera camera;
  final ValueChanged<GeoPoint> onCenterChanged;

  @override
  State<_YandexCenterPicker> createState() => _YandexCenterPickerState();
}

class _YandexCenterPickerState extends State<_YandexCenterPicker>
    implements yandex.MapCameraListener {
  static const _streetZoom = 15.0;

  /// Bino va ko'cha burchagi ko'rinadigan daraja.
  static const _myLocationZoom = 17.0;
  static const _flight = yandex.Animation(
    type: yandex.AnimationType.Smooth,
    duration: 0.5,
  );

  yandex.Map? _map;

  @override
  void initState() {
    super.initState();
    widget.camera.addListener(_flyToTarget);
  }

  @override
  void dispose() {
    widget.camera.removeListener(_flyToTarget);
    _map?.removeCameraListener(this);
    super.dispose();
  }

  void _onMapCreated(yandex.Map map) {
    _map = map;
    final target = widget.camera.target;
    map
      ..move(
        target == null
            ? _positionAt(widget.initial, _streetZoom)
            : _positionAt(target, _myLocationZoom),
      )
      ..addCameraListener(this);
  }

  void _flyToTarget() => _map?.move(
    _positionAt(widget.camera.target!, _myLocationZoom),
    animation: _flight,
  );

  @override
  void onCameraPositionChanged(
    yandex.Map map,
    yandex.CameraPosition cameraPosition,
    yandex.CameraUpdateReason cameraUpdateReason,
    bool finished,
  ) {
    final center = cameraPosition.target;
    widget.onCenterChanged(
      GeoPoint(lat: center.latitude, lon: center.longitude),
    );
  }

  @override
  Widget build(BuildContext context) =>
      _YandexMapView(onCreated: _onMapCreated);
}

class _YandexRidePoints extends StatelessWidget {
  const _YandexRidePoints({required this.pickup, required this.dropoff});

  static const _markerSize = 40.0;

  /// Belgining pastki uchi nuqtaning o'zida turadi.
  static const _tipAnchor = yandex.IconStyle(anchor: math.Point(0.5, 1));

  final GeoPoint pickup;
  final GeoPoint dropoff;

  void _show(yandex.Map map, Size size, ColorScheme colors) {
    final view = fitPoints(pickup, dropoff, size);
    map.move(_positionAt(view.center, view.zoom));
    _mark(map, pickup, colors.primary);
    _mark(map, dropoff, colors.star);
  }

  void _mark(yandex.Map map, GeoPoint point, Color color) =>
      map.mapObjects.addPlacemarkWithViewStyle(
        _toYandex(point),
        yandex.ViewProvider(
          builder: () => Icon(Icons.place, size: _markerSize, color: color),
        ),
        _tipAnchor,
      );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return LayoutBuilder(
      builder: (_, constraints) => _YandexMapView(
        onCreated: (map) => _show(map, constraints.biggest, colors),
      ),
    );
  }
}
