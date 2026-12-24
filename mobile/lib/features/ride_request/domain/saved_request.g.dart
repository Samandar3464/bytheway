// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'saved_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SavedRequest _$SavedRequestFromJson(Map<String, dynamic> json) =>
    _SavedRequest(
      id: json['id'] as String,
      name: json['name'] as String,
      pickup: GeoPoint.fromJson(json['pickup'] as Map<String, dynamic>),
      dropoff: GeoPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
      partySize: (json['partySize'] as num).toInt(),
      pricePerPerson: (json['pricePerPerson'] as num).toInt(),
    );

Map<String, dynamic> _$SavedRequestToJson(_SavedRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'pickup': instance.pickup,
      'dropoff': instance.dropoff,
      'partySize': instance.partySize,
      'pricePerPerson': instance.pricePerPerson,
    };
