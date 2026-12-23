// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'approach.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Approach {

 ApproachState get state; int? get distanceMeters; int? get minutes; GeoPoint? get location; DateTime? get updatedAt;
/// Create a copy of Approach
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ApproachCopyWith<Approach> get copyWith => _$ApproachCopyWithImpl<Approach>(this as Approach, _$identity);

  /// Serializes this Approach to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Approach;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Approach&&(identical(other.state, _this.state) || other.state == _this.state)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters)&&(identical(other.minutes, _this.minutes) || other.minutes == _this.minutes)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Approach;
  return Object.hash(runtimeType,_this.state,_this.distanceMeters,_this.minutes,_this.location,_this.updatedAt);
}

@override
String toString() {
  final _this = this as Approach;
  return 'Approach(state: ${_this.state}, distanceMeters: ${_this.distanceMeters}, minutes: ${_this.minutes}, location: ${_this.location}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $ApproachCopyWith<$Res>  {
  factory $ApproachCopyWith(Approach value, $Res Function(Approach) _then) = _$ApproachCopyWithImpl;
@useResult
$Res call({
 ApproachState state, int? distanceMeters, int? minutes, GeoPoint? location, DateTime? updatedAt
});


$GeoPointCopyWith<$Res>? get location;

}
/// @nodoc
class _$ApproachCopyWithImpl<$Res>
    implements $ApproachCopyWith<$Res> {
  _$ApproachCopyWithImpl(this._self, this._then);

  final Approach _self;
  final $Res Function(Approach) _then;

/// Create a copy of Approach
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? state = null,Object? distanceMeters = freezed,Object? minutes = freezed,Object? location = freezed,Object? updatedAt = freezed,}) {
  return _then(Approach(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ApproachState,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of Approach
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $GeoPointCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [Approach].
extension ApproachPatterns on Approach {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Approach value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Approach() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Approach value)  $default,){
final _that = this;
switch (_that) {
case _Approach():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Approach value)?  $default,){
final _that = this;
switch (_that) {
case _Approach() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( ApproachState state,  int? distanceMeters,  int? minutes,  GeoPoint? location,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Approach() when $default != null:
return $default(_that.state,_that.distanceMeters,_that.minutes,_that.location,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( ApproachState state,  int? distanceMeters,  int? minutes,  GeoPoint? location,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Approach():
return $default(_that.state,_that.distanceMeters,_that.minutes,_that.location,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( ApproachState state,  int? distanceMeters,  int? minutes,  GeoPoint? location,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Approach() when $default != null:
return $default(_that.state,_that.distanceMeters,_that.minutes,_that.location,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Approach implements Approach {
  const _Approach({required this.state, required this.distanceMeters, required this.minutes, required this.location, required this.updatedAt});
  factory _Approach.fromJson(Map<String, dynamic> json) => _$ApproachFromJson(json);

@override final  ApproachState state;
@override final  int? distanceMeters;
@override final  int? minutes;
@override final  GeoPoint? location;
@override final  DateTime? updatedAt;

/// Create a copy of Approach
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ApproachCopyWith<_Approach> get copyWith => __$ApproachCopyWithImpl<_Approach>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ApproachToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Approach&&(identical(other.state, state) || other.state == state)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters)&&(identical(other.minutes, minutes) || other.minutes == minutes)&&(identical(other.location, location) || other.location == location)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,state,distanceMeters,minutes,location,updatedAt);
}

@override
String toString() {
    return 'Approach(state: $state, distanceMeters: $distanceMeters, minutes: $minutes, location: $location, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$ApproachCopyWith<$Res> implements $ApproachCopyWith<$Res> {
  factory _$ApproachCopyWith(_Approach value, $Res Function(_Approach) _then) = __$ApproachCopyWithImpl;
@override @useResult
$Res call({
 ApproachState state, int? distanceMeters, int? minutes, GeoPoint? location, DateTime? updatedAt
});


@override $GeoPointCopyWith<$Res>? get location;

}
/// @nodoc
class __$ApproachCopyWithImpl<$Res>
    implements _$ApproachCopyWith<$Res> {
  __$ApproachCopyWithImpl(this._self, this._then);

  final _Approach _self;
  final $Res Function(_Approach) _then;

/// Create a copy of Approach
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? state = null,Object? distanceMeters = freezed,Object? minutes = freezed,Object? location = freezed,Object? updatedAt = freezed,}) {
  return _then(_Approach(
state: null == state ? _self.state : state // ignore: cast_nullable_to_non_nullable
as ApproachState,distanceMeters: freezed == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int?,minutes: freezed == minutes ? _self.minutes : minutes // ignore: cast_nullable_to_non_nullable
as int?,location: freezed == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of Approach
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res>? get location {
    if (_self.location == null) {
    return null;
  }

  return $GeoPointCopyWith<$Res>(_self.location!, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}

// dart format on
