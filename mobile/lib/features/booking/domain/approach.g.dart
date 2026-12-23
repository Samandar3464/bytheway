// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'approach.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Approach _$ApproachFromJson(Map<String, dynamic> json) => _Approach(
  state: $enumDecode(_$ApproachStateEnumMap, json['state']),
  distanceMeters: (json['distanceMeters'] as num?)?.toInt(),
  minutes: (json['minutes'] as num?)?.toInt(),
  location: json['location'] == null
      ? null
      : GeoPoint.fromJson(json['location'] as Map<String, dynamic>),
  updatedAt: json['updatedAt'] == null
      ? null
      : DateTime.parse(json['updatedAt'] as String),
);

Map<String, dynamic> _$ApproachToJson(_Approach instance) => <String, dynamic>{
  'state': _$ApproachStateEnumMap[instance.state]!,
  'distanceMeters': instance.distanceMeters,
  'minutes': instance.minutes,
  'location': instance.location,
  'updatedAt': instance.updatedAt?.toIso8601String(),
};

const _$ApproachStateEnumMap = {
  ApproachState.notStarted: 'NOT_STARTED',
  ApproachState.onTheWay: 'ON_THE_WAY',
  ApproachState.arrived: 'ARRIVED',
};
