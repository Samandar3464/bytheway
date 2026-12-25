// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RideRequest _$RideRequestFromJson(Map<String, dynamic> json) => _RideRequest(
  id: json['id'] as String,
  status: $enumDecode(_$RideRequestStatusEnumMap, json['status']),
  pickup: GeoPoint.fromJson(json['pickup'] as Map<String, dynamic>),
  dropoff: GeoPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
  departAt: DateTime.parse(json['departAt'] as String),
  expiresAt: DateTime.parse(json['expiresAt'] as String),
  partySize: (json['partySize'] as num).toInt(),
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
);

Map<String, dynamic> _$RideRequestToJson(_RideRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$RideRequestStatusEnumMap[instance.status]!,
      'pickup': instance.pickup,
      'dropoff': instance.dropoff,
      'departAt': instance.departAt.toIso8601String(),
      'expiresAt': instance.expiresAt.toIso8601String(),
      'partySize': instance.partySize,
      'pricePerPerson': instance.pricePerPerson,
    };

const _$RideRequestStatusEnumMap = {
  RideRequestStatus.open: 'OPEN',
  RideRequestStatus.matched: 'MATCHED',
  RideRequestStatus.expired: 'EXPIRED',
  RideRequestStatus.cancelled: 'CANCELLED',
};
