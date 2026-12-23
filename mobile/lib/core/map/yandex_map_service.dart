import 'package:material_ui/material_ui.dart';
import 'package:yandex_maps_mapkit/init.dart' as yandex;
import 'package:yandex_maps_mapkit/mapkit.dart' as yandex;
import 'package:yandex_maps_mapkit/mapkit_factory.dart' as yandex;
import 'package:yandex_maps_mapkit/yandex_map.dart' as yandex;

import '../../app/config.dart';
import 'geo_point.dart';
import 'map_camera.dart';
import 'map_service.dart';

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

  /// Kalit faqat xarita ochilganda ishlatiladi: bepul kunlik chegara xaritani
  /// ochgan foydalanuvchilar bo'yicha hisoblanadi.
  late final Future<void> _ready = yandex.initMapkit(
    apiKey: AppConfig.mapkitApiKey,
  );
  late final AppLifecycleListener _lifecycle;
  yandex.Map? _map;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _start, onInactive: _stop);
    widget.camera.addListener(_flyToTarget);
  }

  @override
  void dispose() {
    widget.camera.removeListener(_flyToTarget);
    _lifecycle.dispose();
    _map?.removeCameraListener(this);
    _stop();
    super.dispose();
  }

  void _start() {
    if (_map == null || _started) return;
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
    final map = _map = window.map;
    final target = widget.camera.target;
    _start();
    map
      ..nightModeEnabled = Theme.of(context).brightness == Brightness.dark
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

  static yandex.CameraPosition _positionAt(GeoPoint point, double zoom) =>
      yandex.CameraPosition(
        yandex.Point(latitude: point.lat, longitude: point.lon),
        zoom: zoom,
        azimuth: 0,
        tilt: 0,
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
  Widget build(BuildContext context) => FutureBuilder(
    future: _ready,
    builder: (context, snapshot) =>
        snapshot.connectionState == ConnectionState.done
        ? yandex.YandexMap(onMapCreated: _onMapCreated)
        : const Center(child: CircularProgressIndicator()),
  );
}
