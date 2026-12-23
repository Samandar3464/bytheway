// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip_match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TripMatch {

 String get tripId; String get driverName; String? get driverPhotoId;/// Hali baholanmagan bo'lsa, kelmaydi.
 RatingSummary? get driverRating; String get vehicleModel; String get vehicleColor; int get pricePerPerson; int get seats; DateTime get pickupAt; int get pickupDistanceMeters; int get dropoffDistanceMeters;
/// Create a copy of TripMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripMatchCopyWith<TripMatch> get copyWith => _$TripMatchCopyWithImpl<TripMatch>(this as TripMatch, _$identity);

  /// Serializes this TripMatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TripMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TripMatch&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.driverName, _this.driverName) || other.driverName == _this.driverName)&&(identical(other.driverPhotoId, _this.driverPhotoId) || other.driverPhotoId == _this.driverPhotoId)&&(identical(other.driverRating, _this.driverRating) || other.driverRating == _this.driverRating)&&(identical(other.vehicleModel, _this.vehicleModel) || other.vehicleModel == _this.vehicleModel)&&(identical(other.vehicleColor, _this.vehicleColor) || other.vehicleColor == _this.vehicleColor)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson)&&(identical(other.seats, _this.seats) || other.seats == _this.seats)&&(identical(other.pickupAt, _this.pickupAt) || other.pickupAt == _this.pickupAt)&&(identical(other.pickupDistanceMeters, _this.pickupDistanceMeters) || other.pickupDistanceMeters == _this.pickupDistanceMeters)&&(identical(other.dropoffDistanceMeters, _this.dropoffDistanceMeters) || other.dropoffDistanceMeters == _this.dropoffDistanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TripMatch;
  return Object.hash(runtimeType,_this.tripId,_this.driverName,_this.driverPhotoId,_this.driverRating,_this.vehicleModel,_this.vehicleColor,_this.pricePerPerson,_this.seats,_this.pickupAt,_this.pickupDistanceMeters,_this.dropoffDistanceMeters);
}

@override
String toString() {
  final _this = this as TripMatch;
  return 'TripMatch(tripId: ${_this.tripId}, driverName: ${_this.driverName}, driverPhotoId: ${_this.driverPhotoId}, driverRating: ${_this.driverRating}, vehicleModel: ${_this.vehicleModel}, vehicleColor: ${_this.vehicleColor}, pricePerPerson: ${_this.pricePerPerson}, seats: ${_this.seats}, pickupAt: ${_this.pickupAt}, pickupDistanceMeters: ${_this.pickupDistanceMeters}, dropoffDistanceMeters: ${_this.dropoffDistanceMeters})';
}


}

/// @nodoc
abstract mixin class $TripMatchCopyWith<$Res>  {
  factory $TripMatchCopyWith(TripMatch value, $Res Function(TripMatch) _then) = _$TripMatchCopyWithImpl;
@useResult
$Res call({
 String tripId, String driverName, String? driverPhotoId, RatingSummary? driverRating, String vehicleModel, String vehicleColor, int pricePerPerson, int seats, DateTime pickupAt, int pickupDistanceMeters, int dropoffDistanceMeters
});


$RatingSummaryCopyWith<$Res>? get driverRating;

}
/// @nodoc
class _$TripMatchCopyWithImpl<$Res>
    implements $TripMatchCopyWith<$Res> {
  _$TripMatchCopyWithImpl(this._self, this._then);

  final TripMatch _self;
  final $Res Function(TripMatch) _then;

/// Create a copy of TripMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? tripId = null,Object? driverName = null,Object? driverPhotoId = freezed,Object? driverRating = freezed,Object? vehicleModel = null,Object? vehicleColor = null,Object? pricePerPerson = null,Object? seats = null,Object? pickupAt = null,Object? pickupDistanceMeters = null,Object? dropoffDistanceMeters = null,}) {
  return _then(TripMatch(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,driverName: null == driverName ? _self.driverName : driverName // ignore: cast_nullable_to_non_nullable
as String,driverPhotoId: freezed == driverPhotoId ? _self.driverPhotoId : driverPhotoId // ignore: cast_nullable_to_non_nullable
as String?,driverRating: freezed == driverRating ? _self.driverRating : driverRating // ignore: cast_nullable_to_non_nullable
as RatingSummary?,vehicleModel: null == vehicleModel ? _self.vehicleModel : vehicleModel // ignore: cast_nullable_to_non_nullable
as String,vehicleColor: null == vehicleColor ? _self.vehicleColor : vehicleColor // ignore: cast_nullable_to_non_nullable
as String,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,pickupDistanceMeters: null == pickupDistanceMeters ? _self.pickupDistanceMeters : pickupDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,dropoffDistanceMeters: null == dropoffDistanceMeters ? _self.dropoffDistanceMeters : dropoffDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of TripMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res>? get driverRating {
    if (_self.driverRating == null) {
    return null;
  }

  return $RatingSummaryCopyWith<$Res>(_self.driverRating!, (value) {
    return _then(_self.copyWith(driverRating: value));
  });
}
}


/// Adds pattern-matching-related methods to [TripMatch].
extension TripMatchPatterns on TripMatch {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TripMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TripMatch() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TripMatch value)  $default,){
final _that = this;
switch (_that) {
case _TripMatch():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TripMatch value)?  $default,){
final _that = this;
switch (_that) {
case _TripMatch() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String tripId,  String driverName,  String? driverPhotoId,  RatingSummary? driverRating,  String vehicleModel,  String vehicleColor,  int pricePerPerson,  int seats,  DateTime pickupAt,  int pickupDistanceMeters,  int dropoffDistanceMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TripMatch() when $default != null:
return $default(_that.tripId,_that.driverName,_that.driverPhotoId,_that.driverRating,_that.vehicleModel,_that.vehicleColor,_that.pricePerPerson,_that.seats,_that.pickupAt,_that.pickupDistanceMeters,_that.dropoffDistanceMeters);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String tripId,  String driverName,  String? driverPhotoId,  RatingSummary? driverRating,  String vehicleModel,  String vehicleColor,  int pricePerPerson,  int seats,  DateTime pickupAt,  int pickupDistanceMeters,  int dropoffDistanceMeters)  $default,) {final _that = this;
switch (_that) {
case _TripMatch():
return $default(_that.tripId,_that.driverName,_that.driverPhotoId,_that.driverRating,_that.vehicleModel,_that.vehicleColor,_that.pricePerPerson,_that.seats,_that.pickupAt,_that.pickupDistanceMeters,_that.dropoffDistanceMeters);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String tripId,  String driverName,  String? driverPhotoId,  RatingSummary? driverRating,  String vehicleModel,  String vehicleColor,  int pricePerPerson,  int seats,  DateTime pickupAt,  int pickupDistanceMeters,  int dropoffDistanceMeters)?  $default,) {final _that = this;
switch (_that) {
case _TripMatch() when $default != null:
return $default(_that.tripId,_that.driverName,_that.driverPhotoId,_that.driverRating,_that.vehicleModel,_that.vehicleColor,_that.pricePerPerson,_that.seats,_that.pickupAt,_that.pickupDistanceMeters,_that.dropoffDistanceMeters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TripMatch implements TripMatch {
  const _TripMatch({required this.tripId, required this.driverName, required this.driverPhotoId, required this.driverRating, required this.vehicleModel, required this.vehicleColor, required this.pricePerPerson, required this.seats, required this.pickupAt, required this.pickupDistanceMeters, required this.dropoffDistanceMeters});
  factory _TripMatch.fromJson(Map<String, dynamic> json) => _$TripMatchFromJson(json);

@override final  String tripId;
@override final  String driverName;
@override final  String? driverPhotoId;
/// Hali baholanmagan bo'lsa, kelmaydi.
@override final  RatingSummary? driverRating;
@override final  String vehicleModel;
@override final  String vehicleColor;
@override final  int pricePerPerson;
@override final  int seats;
@override final  DateTime pickupAt;
@override final  int pickupDistanceMeters;
@override final  int dropoffDistanceMeters;

/// Create a copy of TripMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripMatchCopyWith<_TripMatch> get copyWith => __$TripMatchCopyWithImpl<_TripMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripMatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TripMatch&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.driverName, driverName) || other.driverName == driverName)&&(identical(other.driverPhotoId, driverPhotoId) || other.driverPhotoId == driverPhotoId)&&(identical(other.driverRating, driverRating) || other.driverRating == driverRating)&&(identical(other.vehicleModel, vehicleModel) || other.vehicleModel == vehicleModel)&&(identical(other.vehicleColor, vehicleColor) || other.vehicleColor == vehicleColor)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson)&&(identical(other.seats, seats) || other.seats == seats)&&(identical(other.pickupAt, pickupAt) || other.pickupAt == pickupAt)&&(identical(other.pickupDistanceMeters, pickupDistanceMeters) || other.pickupDistanceMeters == pickupDistanceMeters)&&(identical(other.dropoffDistanceMeters, dropoffDistanceMeters) || other.dropoffDistanceMeters == dropoffDistanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,tripId,driverName,driverPhotoId,driverRating,vehicleModel,vehicleColor,pricePerPerson,seats,pickupAt,pickupDistanceMeters,dropoffDistanceMeters);
}

@override
String toString() {
    return 'TripMatch(tripId: $tripId, driverName: $driverName, driverPhotoId: $driverPhotoId, driverRating: $driverRating, vehicleModel: $vehicleModel, vehicleColor: $vehicleColor, pricePerPerson: $pricePerPerson, seats: $seats, pickupAt: $pickupAt, pickupDistanceMeters: $pickupDistanceMeters, dropoffDistanceMeters: $dropoffDistanceMeters)';
}


}

/// @nodoc
abstract mixin class _$TripMatchCopyWith<$Res> implements $TripMatchCopyWith<$Res> {
  factory _$TripMatchCopyWith(_TripMatch value, $Res Function(_TripMatch) _then) = __$TripMatchCopyWithImpl;
@override @useResult
$Res call({
 String tripId, String driverName, String? driverPhotoId, RatingSummary? driverRating, String vehicleModel, String vehicleColor, int pricePerPerson, int seats, DateTime pickupAt, int pickupDistanceMeters, int dropoffDistanceMeters
});


@override $RatingSummaryCopyWith<$Res>? get driverRating;

}
/// @nodoc
class __$TripMatchCopyWithImpl<$Res>
    implements _$TripMatchCopyWith<$Res> {
  __$TripMatchCopyWithImpl(this._self, this._then);

  final _TripMatch _self;
  final $Res Function(_TripMatch) _then;

/// Create a copy of TripMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? tripId = null,Object? driverName = null,Object? driverPhotoId = freezed,Object? driverRating = freezed,Object? vehicleModel = null,Object? vehicleColor = null,Object? pricePerPerson = null,Object? seats = null,Object? pickupAt = null,Object? pickupDistanceMeters = null,Object? dropoffDistanceMeters = null,}) {
  return _then(_TripMatch(
tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,driverName: null == driverName ? _self.driverName : driverName // ignore: cast_nullable_to_non_nullable
as String,driverPhotoId: freezed == driverPhotoId ? _self.driverPhotoId : driverPhotoId // ignore: cast_nullable_to_non_nullable
as String?,driverRating: freezed == driverRating ? _self.driverRating : driverRating // ignore: cast_nullable_to_non_nullable
as RatingSummary?,vehicleModel: null == vehicleModel ? _self.vehicleModel : vehicleModel // ignore: cast_nullable_to_non_nullable
as String,vehicleColor: null == vehicleColor ? _self.vehicleColor : vehicleColor // ignore: cast_nullable_to_non_nullable
as String,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,pickupDistanceMeters: null == pickupDistanceMeters ? _self.pickupDistanceMeters : pickupDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,dropoffDistanceMeters: null == dropoffDistanceMeters ? _self.dropoffDistanceMeters : dropoffDistanceMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of TripMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res>? get driverRating {
    if (_self.driverRating == null) {
    return null;
  }

  return $RatingSummaryCopyWith<$Res>(_self.driverRating!, (value) {
    return _then(_self.copyWith(driverRating: value));
  });
}
}

// dart format on
