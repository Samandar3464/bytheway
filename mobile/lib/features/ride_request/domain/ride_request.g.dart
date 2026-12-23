// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ride_request.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RideRequest _$RideRequestFromJson(Map<String, dynamic> json) => _RideRequest(
  id: json['id'] as String,
  status: $enumDecode(_$RideRequestStatusEnumMap, json['status']),
  departAt: DateTime.parse(json['departAt'] as String),
  partySize: (json['partySize'] as num).toInt(),
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
);

Map<String, dynamic> _$RideRequestToJson(_RideRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'status': _$RideRequestStatusEnumMap[instance.status]!,
      'departAt': instance.departAt.toIso8601String(),
      'partySize': instance.partySize,
      'pricePerPerson': instance.pricePerPerson,
    };

const _$RideRequestStatusEnumMap = {
  RideRequestStatus.open: 'OPEN',
  RideRequestStatus.matched: 'MATCHED',
  RideRequestStatus.expired: 'EXPIRED',
  RideRequestStatus.cancelled: 'CANCELLED',
};
