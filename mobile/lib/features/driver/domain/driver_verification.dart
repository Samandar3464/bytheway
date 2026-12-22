import 'package:freezed_annotation/freezed_annotation.dart';

part 'driver_verification.freezed.dart';
part 'driver_verification.g.dart';

enum VerificationStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('APPROVED')
  approved,
  @JsonValue('REJECTED')
  rejected,
}

@freezed
abstract class Vehicle with _$Vehicle {
  const factory Vehicle({
    required String model,
    required String plate,
    required String color,
    required int seats,
  }) = _Vehicle;

  factory Vehicle.fromJson(Map<String, dynamic> json) =>
      _$VehicleFromJson(json);
}

@freezed
abstract class DriverVerification with _$DriverVerification {
  const factory DriverVerification({
    required VerificationStatus status,
    required Vehicle vehicle,
    String? rejectionReason,
  }) = _DriverVerification;

  factory DriverVerification.fromJson(Map<String, dynamic> json) =>
      _$DriverVerificationFromJson(json);
}

/// Yuborishga tayyor ariza. Rasmlar telefondagi fayl yo'li bilan beriladi.
@freezed
abstract class DriverApplication with _$DriverApplication {
  const factory DriverApplication({
    required Vehicle vehicle,
    required String driverLicensePath,
    required String vehicleRegistrationPath,
  }) = _DriverApplication;
}
