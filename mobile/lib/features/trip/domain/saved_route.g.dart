// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_route.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SavedRoute _$SavedRouteFromJson(Map<String, dynamic> json) => _SavedRoute(
  name: json['name'] as String,
  start: GeoPoint.fromJson(json['start'] as Map<String, dynamic>),
  end: GeoPoint.fromJson(json['end'] as Map<String, dynamic>),
  radiusKm: (json['radiusKm'] as num).toDouble(),
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
);

Map<String, dynamic> _$SavedRouteToJson(_SavedRoute instance) =>
    <String, dynamic>{
      'name': instance.name,
      'start': instance.start,
      'end': instance.end,
      'radiusKm': instance.radiusKm,
      'pricePerPerson': instance.pricePerPerson,
    };
