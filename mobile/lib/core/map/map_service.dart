import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'geo_point.dart';
import 'map_camera.dart';
import 'yandex_map_service.dart';

/// Xarita chegarasi: boshqa xaritaga o'tilsa, faqat shu interfeysning yangi
/// amalga oshirilishi yoziladi.
abstract interface class MapService {
  /// Markazi tanlanayotgan nuqta bo'lgan xarita.
  Widget centerPicker({
    required GeoPoint initial,
    required MapCamera camera,
    required ValueChanged<GeoPoint> onCenterChanged,
  });

  /// Yo'lovchining chiqish va tushish nuqtasi belgilangan xarita.
  Widget ridePoints({required GeoPoint pickup, required GeoPoint dropoff});
}

final mapServiceProvider = Provider<MapService>(
  (_) => const YandexMapService(),
);
