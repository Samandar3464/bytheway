// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SavedRoute _$SavedRouteFromJson(Map<String, dynamic> json) => _SavedRoute(
  id: json['id'] as String,
  name: json['name'] as String,
  start: GeoPoint.fromJson(json['start'] as Map<String, dynamic>),
  end: GeoPoint.fromJson(json['end'] as Map<String, dynamic>),
  radiusKm: (json['radiusKm'] as num).toDouble(),
  seats: (json['seats'] as num).toInt(),
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
);

Map<String, dynamic> _$SavedRouteToJson(_SavedRoute instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'start': instance.start,
      'end': instance.end,
      'radiusKm': instance.radiusKm,
      'seats': instance.seats,
      'pricePerPerson': instance.pricePerPerson,
    };
