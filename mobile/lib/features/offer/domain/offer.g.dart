// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'offer.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Offer _$OfferFromJson(Map<String, dynamic> json) => _Offer(
  id: json['id'] as String,
  status: $enumDecode(_$OfferStatusEnumMap, json['status']),
  iAmDriver: json['iAmDriver'] as bool,
  proposedByMe: json['proposedByMe'] as bool,
  counterpartName: json['counterpartName'] as String,
  counterpartPhotoId: json['counterpartPhotoId'] as String?,
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
  partySize: (json['partySize'] as num).toInt(),
  pickupAt: DateTime.parse(json['pickupAt'] as String),
  expiresAt: DateTime.parse(json['expiresAt'] as String),
);

Map<String, dynamic> _$OfferToJson(_Offer instance) => <String, dynamic>{
  'id': instance.id,
  'status': _$OfferStatusEnumMap[instance.status]!,
  'iAmDriver': instance.iAmDriver,
  'proposedByMe': instance.proposedByMe,
  'counterpartName': instance.counterpartName,
  'counterpartPhotoId': instance.counterpartPhotoId,
  'pricePerPerson': instance.pricePerPerson,
  'partySize': instance.partySize,
  'pickupAt': instance.pickupAt.toIso8601String(),
  'expiresAt': instance.expiresAt.toIso8601String(),
};

const _$OfferStatusEnumMap = {
  OfferStatus.pending: 'PENDING',
  OfferStatus.accepted: 'ACCEPTED',
  OfferStatus.rejected: 'REJECTED',
  OfferStatus.countered: 'COUNTERED',
  OfferStatus.expired: 'EXPIRED',
  OfferStatus.cancelled: 'CANCELLED',
};
