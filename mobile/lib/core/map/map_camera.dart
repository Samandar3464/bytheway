import 'package:flutter/foundation.dart';

import 'geo_point.dart';

/// Ochiq xaritani boshqa joyga suradi.
class MapCamera extends ChangeNotifier {
  /// Oxirgi so'ralgan joy. Xarita hali tayyor bo'lmasa, shu yerdan ochiladi.
  GeoPoint? target;

  void moveTo(GeoPoint point) {
    target = point;
    notifyListeners();
  }
}
