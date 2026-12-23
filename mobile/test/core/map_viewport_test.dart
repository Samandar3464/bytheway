import 'dart:math';
import 'dart:ui';

import 'package:bytheway/core/map/geo_point.dart';
import 'package:bytheway/core/map/map_viewport.dart';
import 'package:flutter_test/flutter_test.dart';

const _mapSize = Size(400, 600);
const _west = GeoPoint(lat: 41.30, lon: 69.20);

double _pixelsBetweenLongitudes(double degrees, double zoom) =>
    degrees / 360 * 256 * pow(2, zoom);

void main() {
  test('keeps both points inside the map with a margin', () {
    const east = GeoPoint(lat: 41.30, lon: 69.30);

    final view = fitPoints(_west, east, _mapSize);

    expect(view.center.lon, closeTo(69.25, 1e-9));
    expect(_pixelsBetweenLongitudes(0.1, view.zoom), closeTo(400 - 144, 1));
  });

  test('zooms out more for points further apart north to south', () {
    final near = fitPoints(
      _west,
      const GeoPoint(lat: 41.35, lon: 69.20),
      _mapSize,
    );
    final far = fitPoints(
      _west,
      const GeoPoint(lat: 41.40, lon: 69.20),
      _mapSize,
    );

    expect(far.zoom, closeTo(near.zoom - 1, 0.01));
  });

  test('keeps the streets visible when the points are the same', () {
    expect(fitPoints(_west, _west, _mapSize).zoom, 16);
  });
}
