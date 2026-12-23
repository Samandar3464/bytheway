import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'trip.freezed.dart';
part 'trip.g.dart';

enum TripStatus {
  @JsonValue('PLANNED')
  planned,
  @JsonValue('ACTIVE')
  active,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('CANCELLED')
  cancelled,
}

@freezed
abstract class Trip with _$Trip {
  const factory Trip({
    required String id,
    required TripStatus status,
    required DateTime departAt,
    required int seats,
    required double radiusKm,
    required int pricePerPerson,
    required int distanceMeters,
  }) = _Trip;

  factory Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);
}

/// Haydovchi e'lon qilmoqchi bo'lgan safar.
@freezed
abstract class NewTrip with _$NewTrip {
  const factory NewTrip({
    required GeoPoint start,
    required GeoPoint end,
    required DateTime departAt,
    required int seats,
    required double radiusKm,
    required int pricePerPerson,
  }) = _NewTrip;
}
