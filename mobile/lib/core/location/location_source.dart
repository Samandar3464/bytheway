import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../map/geo_point.dart';
import 'device_location_source.dart';

/// Telefon joylashuvi. Faqat yo'ldagi safarda ishlatiladi.
abstract interface class LocationSource {
  /// Ruxsat so'raydi. Rad etilgan yoki GPS o'chiq bo'lsa, `false`.
  Future<bool> ensureAllowed();

  /// Ruxsat so'ramasdan tekshiradi.
  Future<bool> isAllowed();

  /// Ekran o'chiq bo'lganda ham ishlaydi. Tinglash to'xtasa, joylashuv ham
  /// o'chadi. Android shu vaqtda doimiy bildirishnoma ko'rsatadi.
  Stream<GeoPoint> watch({
    required String notificationTitle,
    required String notificationText,
  });
}

final locationSourceProvider = Provider<LocationSource>(
  (ref) => const DeviceLocationSource(),
);
