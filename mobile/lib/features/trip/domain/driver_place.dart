import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'driver_place.freezed.dart';
part 'driver_place.g.dart';

/// Yo'ldagi haydovchi har necha soniyada yangi joyini yuboradi.
const driverPlaceRefresh = Duration(seconds: 10);

/// Kelishuvdan oldin yo'lovchiga ko'rinadigan haydovchi joyi.
@freezed
abstract class DriverPlace with _$DriverPlace {
  const factory DriverPlace({
    required bool onTheWay,

    /// Yo'lga chiqmagan bo'lsa, safar boshlanadigan joy.
    required GeoPoint location,
    required DateTime departAt,
    required DateTime? updatedAt,
  }) = _DriverPlace;

  factory DriverPlace.fromJson(Map<String, dynamic> json) =>
      _$DriverPlaceFromJson(json);
}

/// Haydovchi va uni kutadigan yo'lovchining chiqish joyi.
@freezed
abstract class DriverNearPickup with _$DriverNearPickup {
  const factory DriverNearPickup({
    required DriverPlace driver,
    required GeoPoint pickup,
  }) = _DriverNearPickup;

  factory DriverNearPickup.fromJson(Map<String, dynamic> json) =>
      _$DriverNearPickupFromJson(json);
}
