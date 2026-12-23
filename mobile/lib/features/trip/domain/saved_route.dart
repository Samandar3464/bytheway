import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'saved_route.freezed.dart';
part 'saved_route.g.dart';

/// Haydovchining doimiy yo'nalishi, e'lon formasini to'ldiradi.
@freezed
abstract class SavedRoute with _$SavedRoute {
  const factory SavedRoute({
    required String name,
    required GeoPoint start,
    required GeoPoint end,
    required double radiusKm,
    required int pricePerPerson,
  }) = _SavedRoute;

  factory SavedRoute.fromJson(Map<String, dynamic> json) =>
      _$SavedRouteFromJson(json);
}
