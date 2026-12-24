// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Trip _$TripFromJson(Map<String, dynamic> json) => _Trip(
  id: json['id'] as String,
  status: $enumDecode(_$TripStatusEnumMap, json['status']),
  start: GeoPoint.fromJson(json['start'] as Map<String, dynamic>),
  end: GeoPoint.fromJson(json['end'] as Map<String, dynamic>),
  departAt: DateTime.parse(json['departAt'] as String),
  seats: (json['seats'] as num).toInt(),
  radiusKm: (json['radiusKm'] as num).toDouble(),
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
  distanceMeters: (json['distanceMeters'] as num).toInt(),
);

Map<String, dynamic> _$TripToJson(_Trip instance) => <String, dynamic>{
  'id': instance.id,
  'status': _$TripStatusEnumMap[instance.status]!,
  'start': instance.start,
  'end': instance.end,
  'departAt': instance.departAt.toIso8601String(),
  'seats': instance.seats,
  'radiusKm': instance.radiusKm,
  'pricePerPerson': instance.pricePerPerson,
  'distanceMeters': instance.distanceMeters,
};

const _$TripStatusEnumMap = {
  TripStatus.planned: 'PLANNED',
  TripStatus.active: 'ACTIVE',
  TripStatus.completed: 'COMPLETED',
  TripStatus.cancelled: 'CANCELLED',
};
