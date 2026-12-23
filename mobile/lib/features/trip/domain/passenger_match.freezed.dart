// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'passenger_match.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PassengerMatch {

 String get rideRequestId; String get passengerName; String? get passengerPhotoId;/// Hali baholanmagan bo'lsa, kelmaydi.
 RatingSummary? get passengerRating; GeoPoint get pickup; GeoPoint get dropoff; int get partySize; int get pricePerPerson; DateTime get pickupAt;/// Marshrut hisobi ishlamay turgan bo'lsa, kelmaydi.
 int? get extraDistanceMeters;
/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PassengerMatchCopyWith<PassengerMatch> get copyWith => _$PassengerMatchCopyWithImpl<PassengerMatch>(this as PassengerMatch, _$identity);

  /// Serializes this PassengerMatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as PassengerMatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PassengerMatch&&(identical(other.rideRequestId, _this.rideRequestId) || other.rideRequestId == _this.rideRequestId)&&(identical(other.passengerName, _this.passengerName) || other.passengerName == _this.passengerName)&&(identical(other.passengerPhotoId, _this.passengerPhotoId) || other.passengerPhotoId == _this.passengerPhotoId)&&(identical(other.passengerRating, _this.passengerRating) || other.passengerRating == _this.passengerRating)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.dropoff, _this.dropoff) || other.dropoff == _this.dropoff)&&(identical(other.partySize, _this.partySize) || other.partySize == _this.partySize)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson)&&(identical(other.pickupAt, _this.pickupAt) || other.pickupAt == _this.pickupAt)&&(identical(other.extraDistanceMeters, _this.extraDistanceMeters) || other.extraDistanceMeters == _this.extraDistanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as PassengerMatch;
  return Object.hash(runtimeType,_this.rideRequestId,_this.passengerName,_this.passengerPhotoId,_this.passengerRating,_this.pickup,_this.dropoff,_this.partySize,_this.pricePerPerson,_this.pickupAt,_this.extraDistanceMeters);
}

@override
String toString() {
  final _this = this as PassengerMatch;
  return 'PassengerMatch(rideRequestId: ${_this.rideRequestId}, passengerName: ${_this.passengerName}, passengerPhotoId: ${_this.passengerPhotoId}, passengerRating: ${_this.passengerRating}, pickup: ${_this.pickup}, dropoff: ${_this.dropoff}, partySize: ${_this.partySize}, pricePerPerson: ${_this.pricePerPerson}, pickupAt: ${_this.pickupAt}, extraDistanceMeters: ${_this.extraDistanceMeters})';
}


}

/// @nodoc
abstract mixin class $PassengerMatchCopyWith<$Res>  {
  factory $PassengerMatchCopyWith(PassengerMatch value, $Res Function(PassengerMatch) _then) = _$PassengerMatchCopyWithImpl;
@useResult
$Res call({
 String rideRequestId, String passengerName, String? passengerPhotoId, RatingSummary? passengerRating, GeoPoint pickup, GeoPoint dropoff, int partySize, int pricePerPerson, DateTime pickupAt, int? extraDistanceMeters
});


$RatingSummaryCopyWith<$Res>? get passengerRating;$GeoPointCopyWith<$Res> get pickup;$GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class _$PassengerMatchCopyWithImpl<$Res>
    implements $PassengerMatchCopyWith<$Res> {
  _$PassengerMatchCopyWithImpl(this._self, this._then);

  final PassengerMatch _self;
  final $Res Function(PassengerMatch) _then;

/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? rideRequestId = null,Object? passengerName = null,Object? passengerPhotoId = freezed,Object? passengerRating = freezed,Object? pickup = null,Object? dropoff = null,Object? partySize = null,Object? pricePerPerson = null,Object? pickupAt = null,Object? extraDistanceMeters = freezed,}) {
  return _then(PassengerMatch(
rideRequestId: null == rideRequestId ? _self.rideRequestId : rideRequestId // ignore: cast_nullable_to_non_nullable
as String,passengerName: null == passengerName ? _self.passengerName : passengerName // ignore: cast_nullable_to_non_nullable
as String,passengerPhotoId: freezed == passengerPhotoId ? _self.passengerPhotoId : passengerPhotoId // ignore: cast_nullable_to_non_nullable
as String?,passengerRating: freezed == passengerRating ? _self.passengerRating : passengerRating // ignore: cast_nullable_to_non_nullable
as RatingSummary?,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,extraDistanceMeters: freezed == extraDistanceMeters ? _self.extraDistanceMeters : extraDistanceMeters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}
/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res>? get passengerRating {
    if (_self.passengerRating == null) {
    return null;
  }

  return $RatingSummaryCopyWith<$Res>(_self.passengerRating!, (value) {
    return _then(_self.copyWith(passengerRating: value));
  });
}/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}


/// Adds pattern-matching-related methods to [PassengerMatch].
extension PassengerMatchPatterns on PassengerMatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PassengerMatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PassengerMatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PassengerMatch value)  $default,){
final _that = this;
switch (_that) {
case _PassengerMatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PassengerMatch value)?  $default,){
final _that = this;
switch (_that) {
case _PassengerMatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String rideRequestId,  String passengerName,  String? passengerPhotoId,  RatingSummary? passengerRating,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson,  DateTime pickupAt,  int? extraDistanceMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PassengerMatch() when $default != null:
return $default(_that.rideRequestId,_that.passengerName,_that.passengerPhotoId,_that.passengerRating,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson,_that.pickupAt,_that.extraDistanceMeters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String rideRequestId,  String passengerName,  String? passengerPhotoId,  RatingSummary? passengerRating,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson,  DateTime pickupAt,  int? extraDistanceMeters)  $default,) {final _that = this;
switch (_that) {
case _PassengerMatch():
return $default(_that.rideRequestId,_that.passengerName,_that.passengerPhotoId,_that.passengerRating,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson,_that.pickupAt,_that.extraDistanceMeters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String rideRequestId,  String passengerName,  String? passengerPhotoId,  RatingSummary? passengerRating,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson,  DateTime pickupAt,  int? extraDistanceMeters)?  $default,) {final _that = this;
switch (_that) {
case _PassengerMatch() when $default != null:
return $default(_that.rideRequestId,_that.passengerName,_that.passengerPhotoId,_that.passengerRating,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson,_that.pickupAt,_that.extraDistanceMeters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PassengerMatch implements PassengerMatch {
  const _PassengerMatch({required this.rideRequestId, required this.passengerName, required this.passengerPhotoId, required this.passengerRating, required this.pickup, required this.dropoff, required this.partySize, required this.pricePerPerson, required this.pickupAt, required this.extraDistanceMeters});
  factory _PassengerMatch.fromJson(Map<String, dynamic> json) => _$PassengerMatchFromJson(json);

@override final  String rideRequestId;
@override final  String passengerName;
@override final  String? passengerPhotoId;
/// Hali baholanmagan bo'lsa, kelmaydi.
@override final  RatingSummary? passengerRating;
@override final  GeoPoint pickup;
@override final  GeoPoint dropoff;
@override final  int partySize;
@override final  int pricePerPerson;
@override final  DateTime pickupAt;
/// Marshrut hisobi ishlamay turgan bo'lsa, kelmaydi.
@override final  int? extraDistanceMeters;

/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PassengerMatchCopyWith<_PassengerMatch> get copyWith => __$PassengerMatchCopyWithImpl<_PassengerMatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PassengerMatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _PassengerMatch&&(identical(other.rideRequestId, rideRequestId) || other.rideRequestId == rideRequestId)&&(identical(other.passengerName, passengerName) || other.passengerName == passengerName)&&(identical(other.passengerPhotoId, passengerPhotoId) || other.passengerPhotoId == passengerPhotoId)&&(identical(other.passengerRating, passengerRating) || other.passengerRating == passengerRating)&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.dropoff, dropoff) || other.dropoff == dropoff)&&(identical(other.partySize, partySize) || other.partySize == partySize)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson)&&(identical(other.pickupAt, pickupAt) || other.pickupAt == pickupAt)&&(identical(other.extraDistanceMeters, extraDistanceMeters) || other.extraDistanceMeters == extraDistanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,rideRequestId,passengerName,passengerPhotoId,passengerRating,pickup,dropoff,partySize,pricePerPerson,pickupAt,extraDistanceMeters);
}

@override
String toString() {
    return 'PassengerMatch(rideRequestId: $rideRequestId, passengerName: $passengerName, passengerPhotoId: $passengerPhotoId, passengerRating: $passengerRating, pickup: $pickup, dropoff: $dropoff, partySize: $partySize, pricePerPerson: $pricePerPerson, pickupAt: $pickupAt, extraDistanceMeters: $extraDistanceMeters)';
}


}

/// @nodoc
abstract mixin class _$PassengerMatchCopyWith<$Res> implements $PassengerMatchCopyWith<$Res> {
  factory _$PassengerMatchCopyWith(_PassengerMatch value, $Res Function(_PassengerMatch) _then) = __$PassengerMatchCopyWithImpl;
@override @useResult
$Res call({
 String rideRequestId, String passengerName, String? passengerPhotoId, RatingSummary? passengerRating, GeoPoint pickup, GeoPoint dropoff, int partySize, int pricePerPerson, DateTime pickupAt, int? extraDistanceMeters
});


@override $RatingSummaryCopyWith<$Res>? get passengerRating;@override $GeoPointCopyWith<$Res> get pickup;@override $GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class __$PassengerMatchCopyWithImpl<$Res>
    implements _$PassengerMatchCopyWith<$Res> {
  __$PassengerMatchCopyWithImpl(this._self, this._then);

  final _PassengerMatch _self;
  final $Res Function(_PassengerMatch) _then;

/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? rideRequestId = null,Object? passengerName = null,Object? passengerPhotoId = freezed,Object? passengerRating = freezed,Object? pickup = null,Object? dropoff = null,Object? partySize = null,Object? pricePerPerson = null,Object? pickupAt = null,Object? extraDistanceMeters = freezed,}) {
  return _then(_PassengerMatch(
rideRequestId: null == rideRequestId ? _self.rideRequestId : rideRequestId // ignore: cast_nullable_to_non_nullable
as String,passengerName: null == passengerName ? _self.passengerName : passengerName // ignore: cast_nullable_to_non_nullable
as String,passengerPhotoId: freezed == passengerPhotoId ? _self.passengerPhotoId : passengerPhotoId // ignore: cast_nullable_to_non_nullable
as String?,passengerRating: freezed == passengerRating ? _self.passengerRating : passengerRating // ignore: cast_nullable_to_non_nullable
as RatingSummary?,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,extraDistanceMeters: freezed == extraDistanceMeters ? _self.extraDistanceMeters : extraDistanceMeters // ignore: cast_nullable_to_non_nullable
as int?,
  ));
}

/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$RatingSummaryCopyWith<$Res>? get passengerRating {
    if (_self.passengerRating == null) {
    return null;
  }

  return $RatingSummaryCopyWith<$Res>(_self.passengerRating!, (value) {
    return _then(_self.copyWith(passengerRating: value));
  });
}/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of PassengerMatch
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}

// dart format on
