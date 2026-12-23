import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'booking.freezed.dart';
part 'booking.g.dart';

enum BookingStatus {
  @JsonValue('ACCEPTED')
  accepted,
  @JsonValue('PICKED_UP')
  pickedUp,
  @JsonValue('COMPLETED')
  completed,
  @JsonValue('CANCELLED')
  cancelled,
  @JsonValue('NO_SHOW')
  noShow,
}

/// Haydovchi yo'lda qo'yadigan belgi.
enum RideMark {
  pickedUp('pickup'),
  droppedOff('dropoff'),
  noShow('no-show');

  const RideMark(this.action);

  final String action;
}

/// Ikki tomon rozi bo'lgan safar.
@freezed
abstract class Booking with _$Booking {
  const factory Booking({
    required String id,
    required BookingStatus status,
    required String tripId,
    required bool iAmDriver,
    required String counterpartName,
    required String? counterpartPhotoId,

    /// Bekor qilingan kelishuvda berilmaydi.
    required String? counterpartPhone,
    required BookedVehicle vehicle,
    required int pricePerPerson,
    required int partySize,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    required DateTime pickupAt,
  }) = _Booking;

  const Booking._();

  factory Booking.fromJson(Map<String, dynamic> json) =>
      _$BookingFromJson(json);

  /// Safar hali tugamagan va bekor bo'lmagan.
  bool get isAhead =>
      status == BookingStatus.accepted || status == BookingStatus.pickedUp;
}

@freezed
abstract class BookedVehicle with _$BookedVehicle {
  const factory BookedVehicle({
    required String model,
    required String color,
    required String plate,
  }) = _BookedVehicle;

  factory BookedVehicle.fromJson(Map<String, dynamic> json) =>
      _$BookedVehicleFromJson(json);
}
