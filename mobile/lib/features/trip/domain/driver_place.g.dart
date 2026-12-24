// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_place.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DriverPlace _$DriverPlaceFromJson(Map<String, dynamic> json) => _DriverPlace(
  onTheWay: json['onTheWay'] as bool,
  location: GeoPoint.fromJson(json['location'] as Map<String, dynamic>),
  departAt: DateTime.parse(json['departAt'] as String),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$DriverPlaceToJson(_DriverPlace instance) =>
    <String, dynamic>{
      'onTheWay': instance.onTheWay,
      'location': instance.location,
      'departAt': instance.departAt.toIso8601String(),
      'updatedAt': instance.updatedAt?.toIso8601String(),
    };

_DriverNearPickup _$DriverNearPickupFromJson(Map<String, dynamic> json) =>
    _DriverNearPickup(
      driver: DriverPlace.fromJson(json['driver'] as Map<String, dynamic>),
      pickup: GeoPoint.fromJson(json['pickup'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$DriverNearPickupToJson(_DriverNearPickup instance) =>
    <String, dynamic>{'driver': instance.driver, 'pickup': instance.pickup};
