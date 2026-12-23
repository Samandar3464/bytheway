// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passenger_match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PassengerMatch _$PassengerMatchFromJson(Map<String, dynamic> json) =>
    _PassengerMatch(
      rideRequestId: json['rideRequestId'] as String,
      passengerName: json['passengerName'] as String,
      passengerPhotoId: json['passengerPhotoId'] as String?,
      passengerRating: json['passengerRating'] == null
          ? null
          : RatingSummary.fromJson(
              json['passengerRating'] as Map<String, dynamic>,
            ),
      pickup: GeoPoint.fromJson(json['pickup'] as Map<String, dynamic>),
      dropoff: GeoPoint.fromJson(json['dropoff'] as Map<String, dynamic>),
      partySize: (json['partySize'] as num).toInt(),
      pricePerPerson: (json['pricePerPerson'] as num).toInt(),
      pickupAt: DateTime.parse(json['pickupAt'] as String),
      extraDistanceMeters: (json['extraDistanceMeters'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PassengerMatchToJson(_PassengerMatch instance) =>
    <String, dynamic>{
      'rideRequestId': instance.rideRequestId,
      'passengerName': instance.passengerName,
      'passengerPhotoId': instance.passengerPhotoId,
      'passengerRating': instance.passengerRating,
      'pickup': instance.pickup,
      'dropoff': instance.dropoff,
      'partySize': instance.partySize,
      'pricePerPerson': instance.pricePerPerson,
      'pickupAt': instance.pickupAt.toIso8601String(),
      'extraDistanceMeters': instance.extraDistanceMeters,
    };
