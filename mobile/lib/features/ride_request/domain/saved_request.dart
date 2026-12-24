import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'saved_request.freezed.dart';
part 'saved_request.g.dart';

/// Yo'lovchining shabloni, e'lon formasini to'ldiradi.
@freezed
abstract class SavedRequest with _$SavedRequest {
  const factory SavedRequest({
    required String id,
    required String name,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    required int partySize,
    required int pricePerPerson,
  }) = _SavedRequest;

  factory SavedRequest.fromJson(Map<String, dynamic> json) =>
      _$SavedRequestFromJson(json);
}

/// Hali saqlanmagan shablon.
@freezed
abstract class NewSavedRequest with _$NewSavedRequest {
  const factory NewSavedRequest({
    required String name,
    required GeoPoint pickup,
    required GeoPoint dropoff,
    required int partySize,
    required int pricePerPerson,
  }) = _NewSavedRequest;
}
