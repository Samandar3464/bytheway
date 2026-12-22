// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'driver_verification.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Vehicle _$VehicleFromJson(Map<String, dynamic> json) => _Vehicle(
  model: json['model'] as String,
  plate: json['plate'] as String,
  color: json['color'] as String,
  seats: (json['seats'] as num).toInt(),
);

Map<String, dynamic> _$VehicleToJson(_Vehicle instance) => <String, dynamic>{
  'model': instance.model,
  'plate': instance.plate,
  'color': instance.color,
  'seats': instance.seats,
};

_DriverVerification _$DriverVerificationFromJson(Map<String, dynamic> json) =>
    _DriverVerification(
      status: $enumDecode(_$VerificationStatusEnumMap, json['status']),
      vehicle: Vehicle.fromJson(json['vehicle'] as Map<String, dynamic>),
      rejectionReason: json['rejectionReason'] as String?,
    );

Map<String, dynamic> _$DriverVerificationToJson(_DriverVerification instance) =>
    <String, dynamic>{
      'status': _$VerificationStatusEnumMap[instance.status]!,
      'vehicle': instance.vehicle,
      'rejectionReason': instance.rejectionReason,
    };

const _$VerificationStatusEnumMap = {
  VerificationStatus.pending: 'PENDING',
  VerificationStatus.approved: 'APPROVED',
  VerificationStatus.rejected: 'REJECTED',
};
