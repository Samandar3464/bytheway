import 'dart:math';
import 'dart:ui';

import 'geo_point.dart';

/// Ikki nuqta ham sig'adigan xarita markazi va kattalashtirish darajasi.
///
/// Xaritaning o'z hisobi ishlatilmaydi: u xarita o'lchami tayyor bo'lgandan
/// keyingina to'g'ri natija beradi.
({GeoPoint center, double zoom}) fitPoints(
  GeoPoint first,
  GeoPoint second,
  Size mapSize,
) {
  final (x1, y1) = _project(first);
  final (x2, y2) = _project(second);
  final zoom = min(
    _zoomToFit((x1 - x2).abs(), mapSize.width),
    _zoomToFit((y1 - y2).abs(), mapSize.height),
  );
  return (
    center: GeoPoint(
      lat: (first.lat + second.lat) / 2,
      lon: (first.lon + second.lon) / 2,
    ),
    zoom: zoom,
  );
}

/// Noldinchi darajada butun dunyo shuncha piksel.
const _worldSize = 256.0;

/// Nuqtalar yaqin bo'lsa ham atrofdagi ko'chalar ko'rinib turadi.
const _maxZoom = 16.0;

/// Belgilar xarita chetiga va undagi tugma, logotip ustiga tushmasin.
const _margin = 72.0;

/// Mercator proyeksiyasi, butun dunyo 0 dan 1 gacha.
(double, double) _project(GeoPoint point) {
  final lat = point.lat * pi / 180;
  return ((point.lon + 180) / 360, (1 - log(tan(lat) + 1 / cos(lat)) / pi) / 2);
}

double _zoomToFit(double span, double size) {
  final room = max(size - 2 * _margin, 1);
  if (span == 0) return _maxZoom;
  return (log(room / (span * _worldSize)) / ln2).clamp(0, _maxZoom).toDouble();
}
