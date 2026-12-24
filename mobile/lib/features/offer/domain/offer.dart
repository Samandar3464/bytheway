import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'offer.freezed.dart';
part 'offer.g.dart';

enum OfferStatus {
  @JsonValue('PENDING')
  pending,
  @JsonValue('ACCEPTED')
  accepted,
  @JsonValue('REJECTED')
  rejected,
  @JsonValue('COUNTERED')
  countered,
  @JsonValue('EXPIRED')
  expired,
  @JsonValue('CANCELLED')
  cancelled,
}

/// Bir tomon yuborgan narx taklifi.
@freezed
abstract class Offer with _$Offer {
  const factory Offer({
    required String id,
    required OfferStatus status,
    required bool iAmDriver,
    required bool proposedByMe,
    required String counterpartName,
    required String? counterpartPhotoId,
    required int pricePerPerson,
    required int partySize,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    required DateTime pickupAt,
    required DateTime expiresAt,
  }) = _Offer;

  factory Offer.fromJson(Map<String, dynamic> json) => _$OfferFromJson(json);
}
