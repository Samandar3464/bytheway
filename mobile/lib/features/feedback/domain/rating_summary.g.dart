// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'rating_summary.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_RatingSummary _$RatingSummaryFromJson(Map<String, dynamic> json) =>
    _RatingSummary(
      average: (json['average'] as num).toDouble(),
      count: (json['count'] as num).toInt(),
    );

Map<String, dynamic> _$RatingSummaryToJson(_RatingSummary instance) =>
    <String, dynamic>{'average': instance.average, 'count': instance.count};
