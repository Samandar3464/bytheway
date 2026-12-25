import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'ride_request.freezed.dart';
part 'ride_request.g.dart';

enum RideRequestStatus {
  @JsonValue('OPEN')
  open,
  @JsonValue('MATCHED')
  matched,
  @JsonValue('EXPIRED')
  expired,
  @JsonValue('CANCELLED')
  cancelled,
}

@freezed
abstract class RideRequest with _$RideRequest {
  const factory RideRequest({
    required String id,
    required RideRequestStatus status,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    required DateTime departAt,

    /// Shu vaqtgacha haydovchilarga ko'rinadi.
    required DateTime expiresAt,
    required int partySize,
    required int pricePerPerson,
  }) = _RideRequest;

  factory RideRequest.fromJson(Map<String, dynamic> json) =>
      _$RideRequestFromJson(json);
}

/// Yo'lovchi qo'ymoqchi bo'lgan e'lon.
@freezed
abstract class NewRideRequest with _$NewRideRequest {
  const factory NewRideRequest({
    required GeoPoint pickup,
    required GeoPoint dropoff,
    required DateTime departAt,
    required int partySize,
    required int pricePerPerson,
  }) = _NewRideRequest;
}
