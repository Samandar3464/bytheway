// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Booking _$BookingFromJson(Map<String, dynamic> json) => _Booking(
  id: json['id'] as String,
  status: $enumDecode(_$BookingStatusEnumMap, json['status']),
  tripId: json['tripId'] as String,
  iAmDriver: json['iAmDriver'] as bool,
  counterpartName: json['counterpartName'] as String,
  counterpartPhotoId: json['counterpartPhotoId'] as String?,
  counterpartPhone: json['counterpartPhone'] as String?,
  vehicle: BookedVehicle.fromJson(json['vehicle'] as Map<String, dynamic>),
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
  partySize: (json['partySize'] as num).toInt(),
  pickup: GeoPoint.fromJson(json['pickup'] as Map<String, dynamic>),
  dropoff: GeoPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
  pickupAt: DateTime.parse(json['pickupAt'] as String),
);

Map<String, dynamic> _$BookingToJson(_Booking instance) => <String, dynamic>{
  'id': instance.id,
  'status': _$BookingStatusEnumMap[instance.status]!,
  'tripId': instance.tripId,
  'iAmDriver': instance.iAmDriver,
  'counterpartName': instance.counterpartName,
  'counterpartPhotoId': instance.counterpartPhotoId,
  'counterpartPhone': instance.counterpartPhone,
  'vehicle': instance.vehicle,
  'pricePerPerson': instance.pricePerPerson,
  'partySize': instance.partySize,
  'pickup': instance.pickup,
  'dropoff': instance.dropoff,
  'pickupAt': instance.pickupAt.toIso8601String(),
};

const _$BookingStatusEnumMap = {
  BookingStatus.accepted: 'ACCEPTED',
  BookingStatus.pickedUp: 'PICKED_UP',
  BookingStatus.completed: 'COMPLETED',
  BookingStatus.cancelled: 'CANCELLED',
  BookingStatus.noShow: 'NO_SHOW',
};

_BookedVehicle _$BookedVehicleFromJson(Map<String, dynamic> json) =>
    _BookedVehicle(
      model: json['model'] as String,
      color: json['color'] as String,
      plate: json['plate'] as String,
    );

Map<String, dynamic> _$BookedVehicleToJson(_BookedVehicle instance) =>
    <String, dynamic>{
      'model': instance.model,
      'color': instance.color,
      'plate': instance.plate,
    };
