import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../core/map/geo_point.dart';

part 'approach.freezed.dart';
part 'approach.g.dart';

enum ApproachState {
  @JsonValue('NOT_STARTED')
  notStarted,
  @JsonValue('ON_THE_WAY')
  onTheWay,
  @JsonValue('ARRIVED')
  arrived,
}

/// Haydovchining yo'lovchiga yaqinlashishi. Yo'lga chiqmagan bo'lsa,
/// qolgan maydonlar bo'sh.
@freezed
abstract class Approach with _$Approach {
  const factory Approach({
    required ApproachState state,
    required int? distanceMeters,
    required int? minutes,
    required GeoPoint? location,
    required DateTime? updatedAt,
  }) = _Approach;

  factory Approach.fromJson(Map<String, dynamic> json) =>
      _$ApproachFromJson(json);
}
