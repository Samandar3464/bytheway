import 'package:freezed_annotation/freezed_annotation.dart';

import '../../feedback/domain/rating_summary.dart';

part 'trip_match.freezed.dart';
part 'trip_match.g.dart';

/// Yo'lovchining yo'nalishiga mos safar.
@freezed
abstract class TripMatch with _$TripMatch {
  const factory TripMatch({
    required String tripId,
    required String driverName,
    required String? driverPhotoId,

    /// Hali baholanmagan bo'lsa, kelmaydi.
    required RatingSummary? driverRating,
    required String vehicleModel,
    required String vehicleColor,
    required int pricePerPerson,
    required int seats,
    required DateTime pickupAt,
    required int pickupDistanceMeters,
    required int dropoffDistanceMeters,
  }) = _TripMatch;

  factory TripMatch.fromJson(Map<String, dynamic> json) =>
      _$TripMatchFromJson(json);
}
