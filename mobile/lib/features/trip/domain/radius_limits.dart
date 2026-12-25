import 'package:freezed_annotation/freezed_annotation.dart';

part 'radius_limits.freezed.dart';
part 'radius_limits.g.dart';

/// Administrator belgilagan radius chegaralari.
@freezed
abstract class RadiusLimits with _$RadiusLimits {
  const factory RadiusLimits({
    required double minKm,
    required double maxKm,
    required double defaultKm,
  }) = _RadiusLimits;

  const RadiusLimits._();

  factory RadiusLimits.fromJson(Map<String, dynamic> json) =>
      _$RadiusLimitsFromJson(json);

  static const _stepKm = 0.5;

  /// Shablon saqlangandan keyin chegara o'zgargan bo'lishi mumkin.
  double within(double km) => km.clamp(minKm, maxKm);

  /// Surilganda 0,5 km qadam bilan, chegaraning o'zi ham tanlanadi.
  double snap(double km) => within((km / _stepKm).round() * _stepKm);
}
