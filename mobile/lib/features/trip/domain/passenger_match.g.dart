// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'passenger_match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PassengerMatch _$PassengerMatchFromJson(Map<String, dynamic> json) =>
    _PassengerMatch(
      rideRequestId: json['rideRequestId'] as String,
      passengerName: json['passengerName'] as String,
      passengerRating: json['passengerRating'] == null
          ? null
          : RatingSummary.fromJson(
              json['passengerRating'] as Map<String, dynamic>,
            ),
      partySize: (json['partySize'] as num).toInt(),
      pricePerPerson: (json['pricePerPerson'] as num).toInt(),
      pickupAt: DateTime.parse(json['pickupAt'] as String),
      extraDistanceMeters: (json['extraDistanceMeters'] as num?)?.toInt(),
    );

Map<String, dynamic> _$PassengerMatchToJson(_PassengerMatch instance) =>
    <String, dynamic>{
      'rideRequestId': instance.rideRequestId,
      'passengerName': instance.passengerName,
      'passengerRating': instance.passengerRating,
      'partySize': instance.partySize,
      'pricePerPerson': instance.pricePerPerson,
      'pickupAt': instance.pickupAt.toIso8601String(),
      'extraDistanceMeters': instance.extraDistanceMeters,
    };
