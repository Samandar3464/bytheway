import 'package:freezed_annotation/freezed_annotation.dart';

part 'rating_summary.freezed.dart';
part 'rating_summary.g.dart';

/// Foydalanuvchining o'rtacha bahosi va nechta baho olgani.
@freezed
abstract class RatingSummary with _$RatingSummary {
  const factory RatingSummary({required double average, required int count}) =
      _RatingSummary;

  factory RatingSummary.fromJson(Map<String, dynamic> json) =>
      _$RatingSummaryFromJson(json);
}
