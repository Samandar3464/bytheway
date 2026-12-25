// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'radius_limits.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RadiusLimits _$RadiusLimitsFromJson(Map<String, dynamic> json) =>
    _RadiusLimits(
      minKm: (json['minKm'] as num).toDouble(),
      maxKm: (json['maxKm'] as num).toDouble(),
      defaultKm: (json['defaultKm'] as num).toDouble(),
    );

Map<String, dynamic> _$RadiusLimitsToJson(_RadiusLimits instance) =>
    <String, dynamic>{
      'minKm': instance.minKm,
      'maxKm': instance.maxKm,
      'defaultKm': instance.defaultKm,
    };
