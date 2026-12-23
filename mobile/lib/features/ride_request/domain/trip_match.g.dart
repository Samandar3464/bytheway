// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'trip_match.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_TripMatch _$TripMatchFromJson(Map<String, dynamic> json) => _TripMatch(
  tripId: json['tripId'] as String,
  driverName: json['driverName'] as String,
  driverPhotoId: json['driverPhotoId'] as String?,
  driverRating: json['driverRating'] == null
      ? null
      : RatingSummary.fromJson(json['driverRating'] as Map<String, dynamic>),
  vehicleModel: json['vehicleModel'] as String,
  vehicleColor: json['vehicleColor'] as String,
  pricePerPerson: (json['pricePerPerson'] as num).toInt(),
  seats: (json['seats'] as num).toInt(),
  pickupAt: DateTime.parse(json['pickupAt'] as String),
  pickupDistanceMeters: (json['pickupDistanceMeters'] as num).toInt(),
  dropoffDistanceMeters: (json['dropoffDistanceMeters'] as num).toInt(),
);

Map<String, dynamic> _$TripMatchToJson(_TripMatch instance) =>
    <String, dynamic>{
      'tripId': instance.tripId,
      'driverName': instance.driverName,
      'driverPhotoId': instance.driverPhotoId,
      'driverRating': instance.driverRating,
      'vehicleModel': instance.vehicleModel,
      'vehicleColor': instance.vehicleColor,
      'pricePerPerson': instance.pricePerPerson,
      'seats': instance.seats,
      'pickupAt': instance.pickupAt.toIso8601String(),
      'pickupDistanceMeters': instance.pickupDistanceMeters,
      'dropoffDistanceMeters': instance.dropoffDistanceMeters,
    };
