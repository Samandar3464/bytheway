import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';
import '../../feedback/domain/rating_summary.dart';

part 'passenger_match.freezed.dart';
part 'passenger_match.g.dart';

/// Haydovchining yo'lidagi yo'lovchi.
@freezed
abstract class PassengerMatch with _$PassengerMatch {
  const factory PassengerMatch({
    required String rideRequestId,
    required String passengerName,
    required String? passengerPhotoId,

    /// Hali baholanmagan bo'lsa, kelmaydi.
    required RatingSummary? passengerRating,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    required int partySize,
    required int pricePerPerson,
    required DateTime pickupAt,

    /// Marshrut hisobi ishlamay turgan bo'lsa, kelmaydi.
    required int? extraDistanceMeters,
  }) = _PassengerMatch;

  factory PassengerMatch.fromJson(Map<String, dynamic> json) =>
      _$PassengerMatchFromJson(json);
}
