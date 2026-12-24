// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'driver_place.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DriverPlace {

 bool get onTheWay;/// Yo'lga chiqmagan bo'lsa, safar boshlanadigan joy.
 GeoPoint get location; DateTime get departAt; DateTime? get updatedAt;
/// Create a copy of DriverPlace
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverPlaceCopyWith<DriverPlace> get copyWith => _$DriverPlaceCopyWithImpl<DriverPlace>(this as DriverPlace, _$identity);

  /// Serializes this DriverPlace to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DriverPlace;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverPlace&&(identical(other.onTheWay, _this.onTheWay) || other.onTheWay == _this.onTheWay)&&(identical(other.location, _this.location) || other.location == _this.location)&&(identical(other.departAt, _this.departAt) || other.departAt == _this.departAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DriverPlace;
  return Object.hash(runtimeType,_this.onTheWay,_this.location,_this.departAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as DriverPlace;
  return 'DriverPlace(onTheWay: ${_this.onTheWay}, location: ${_this.location}, departAt: ${_this.departAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DriverPlaceCopyWith<$Res>  {
  factory $DriverPlaceCopyWith(DriverPlace value, $Res Function(DriverPlace) _then) = _$DriverPlaceCopyWithImpl;
@useResult
$Res call({
 bool onTheWay, GeoPoint location, DateTime departAt, DateTime? updatedAt
});


$GeoPointCopyWith<$Res> get location;

}
/// @nodoc
class _$DriverPlaceCopyWithImpl<$Res>
    implements $DriverPlaceCopyWith<$Res> {
  _$DriverPlaceCopyWithImpl(this._self, this._then);

  final DriverPlace _self;
  final $Res Function(DriverPlace) _then;

/// Create a copy of DriverPlace
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? onTheWay = null,Object? location = null,Object? departAt = null,Object? updatedAt = freezed,}) {
  return _then(DriverPlace(
onTheWay: null == onTheWay ? _self.onTheWay : onTheWay // ignore: cast_nullable_to_non_nullable
as bool,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of DriverPlace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get location {
  
  return $GeoPointCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// Adds pattern-matching-related methods to [DriverPlace].
extension DriverPlacePatterns on DriverPlace {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverPlace value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverPlace() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverPlace value)  $default,){
final _that = this;
switch (_that) {
case _DriverPlace():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverPlace value)?  $default,){
final _that = this;
switch (_that) {
case _DriverPlace() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool onTheWay,  GeoPoint location,  DateTime departAt,  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverPlace() when $default != null:
return $default(_that.onTheWay,_that.location,_that.departAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool onTheWay,  GeoPoint location,  DateTime departAt,  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DriverPlace():
return $default(_that.onTheWay,_that.location,_that.departAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool onTheWay,  GeoPoint location,  DateTime departAt,  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DriverPlace() when $default != null:
return $default(_that.onTheWay,_that.location,_that.departAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DriverPlace implements DriverPlace {
  const _DriverPlace({required this.onTheWay, required this.location, required this.departAt, required this.updatedAt});
  factory _DriverPlace.fromJson(Map<String, dynamic> json) => _$DriverPlaceFromJson(json);

@override final  bool onTheWay;
/// Yo'lga chiqmagan bo'lsa, safar boshlanadigan joy.
@override final  GeoPoint location;
@override final  DateTime departAt;
@override final  DateTime? updatedAt;

/// Create a copy of DriverPlace
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverPlaceCopyWith<_DriverPlace> get copyWith => __$DriverPlaceCopyWithImpl<_DriverPlace>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverPlaceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverPlace&&(identical(other.onTheWay, onTheWay) || other.onTheWay == onTheWay)&&(identical(other.location, location) || other.location == location)&&(identical(other.departAt, departAt) || other.departAt == departAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,onTheWay,location,departAt,updatedAt);
}

@override
String toString() {
    return 'DriverPlace(onTheWay: $onTheWay, location: $location, departAt: $departAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DriverPlaceCopyWith<$Res> implements $DriverPlaceCopyWith<$Res> {
  factory _$DriverPlaceCopyWith(_DriverPlace value, $Res Function(_DriverPlace) _then) = __$DriverPlaceCopyWithImpl;
@override @useResult
$Res call({
 bool onTheWay, GeoPoint location, DateTime departAt, DateTime? updatedAt
});


@override $GeoPointCopyWith<$Res> get location;

}
/// @nodoc
class __$DriverPlaceCopyWithImpl<$Res>
    implements _$DriverPlaceCopyWith<$Res> {
  __$DriverPlaceCopyWithImpl(this._self, this._then);

  final _DriverPlace _self;
  final $Res Function(_DriverPlace) _then;

/// Create a copy of DriverPlace
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? onTheWay = null,Object? location = null,Object? departAt = null,Object? updatedAt = freezed,}) {
  return _then(_DriverPlace(
onTheWay: null == onTheWay ? _self.onTheWay : onTheWay // ignore: cast_nullable_to_non_nullable
as bool,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of DriverPlace
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get location {
  
  return $GeoPointCopyWith<$Res>(_self.location, (value) {
    return _then(_self.copyWith(location: value));
  });
}
}


/// @nodoc
mixin _$DriverNearPickup {

 DriverPlace get driver; GeoPoint get pickup;
/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverNearPickupCopyWith<DriverNearPickup> get copyWith => _$DriverNearPickupCopyWithImpl<DriverNearPickup>(this as DriverNearPickup, _$identity);

  /// Serializes this DriverNearPickup to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DriverNearPickup;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverNearPickup&&(identical(other.driver, _this.driver) || other.driver == _this.driver)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DriverNearPickup;
  return Object.hash(runtimeType,_this.driver,_this.pickup);
}

@override
String toString() {
  final _this = this as DriverNearPickup;
  return 'DriverNearPickup(driver: ${_this.driver}, pickup: ${_this.pickup})';
}


}

/// @nodoc
abstract mixin class $DriverNearPickupCopyWith<$Res>  {
  factory $DriverNearPickupCopyWith(DriverNearPickup value, $Res Function(DriverNearPickup) _then) = _$DriverNearPickupCopyWithImpl;
@useResult
$Res call({
 DriverPlace driver, GeoPoint pickup
});


$DriverPlaceCopyWith<$Res> get driver;$GeoPointCopyWith<$Res> get pickup;

}
/// @nodoc
class _$DriverNearPickupCopyWithImpl<$Res>
    implements $DriverNearPickupCopyWith<$Res> {
  _$DriverNearPickupCopyWithImpl(this._self, this._then);

  final DriverNearPickup _self;
  final $Res Function(DriverNearPickup) _then;

/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? driver = null,Object? pickup = null,}) {
  return _then(DriverNearPickup(
driver: null == driver ? _self.driver : driver // ignore: cast_nullable_to_non_nullable
as DriverPlace,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,
  ));
}
/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DriverPlaceCopyWith<$Res> get driver {
  
  return $DriverPlaceCopyWith<$Res>(_self.driver, (value) {
    return _then(_self.copyWith(driver: value));
  });
}/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}
}


/// Adds pattern-matching-related methods to [DriverNearPickup].
extension DriverNearPickupPatterns on DriverNearPickup {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverNearPickup value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverNearPickup() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverNearPickup value)  $default,){
final _that = this;
switch (_that) {
case _DriverNearPickup():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverNearPickup value)?  $default,){
final _that = this;
switch (_that) {
case _DriverNearPickup() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( DriverPlace driver,  GeoPoint pickup)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverNearPickup() when $default != null:
return $default(_that.driver,_that.pickup);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( DriverPlace driver,  GeoPoint pickup)  $default,) {final _that = this;
switch (_that) {
case _DriverNearPickup():
return $default(_that.driver,_that.pickup);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( DriverPlace driver,  GeoPoint pickup)?  $default,) {final _that = this;
switch (_that) {
case _DriverNearPickup() when $default != null:
return $default(_that.driver,_that.pickup);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DriverNearPickup implements DriverNearPickup {
  const _DriverNearPickup({required this.driver, required this.pickup});
  factory _DriverNearPickup.fromJson(Map<String, dynamic> json) => _$DriverNearPickupFromJson(json);

@override final  DriverPlace driver;
@override final  GeoPoint pickup;

/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverNearPickupCopyWith<_DriverNearPickup> get copyWith => __$DriverNearPickupCopyWithImpl<_DriverNearPickup>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverNearPickupToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverNearPickup&&(identical(other.driver, driver) || other.driver == driver)&&(identical(other.pickup, pickup) || other.pickup == pickup));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,driver,pickup);
}

@override
String toString() {
    return 'DriverNearPickup(driver: $driver, pickup: $pickup)';
}


}

/// @nodoc
abstract mixin class _$DriverNearPickupCopyWith<$Res> implements $DriverNearPickupCopyWith<$Res> {
  factory _$DriverNearPickupCopyWith(_DriverNearPickup value, $Res Function(_DriverNearPickup) _then) = __$DriverNearPickupCopyWithImpl;
@override @useResult
$Res call({
 DriverPlace driver, GeoPoint pickup
});


@override $DriverPlaceCopyWith<$Res> get driver;@override $GeoPointCopyWith<$Res> get pickup;

}
/// @nodoc
class __$DriverNearPickupCopyWithImpl<$Res>
    implements _$DriverNearPickupCopyWith<$Res> {
  __$DriverNearPickupCopyWithImpl(this._self, this._then);

  final _DriverNearPickup _self;
  final $Res Function(_DriverNearPickup) _then;

/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? driver = null,Object? pickup = null,}) {
  return _then(_DriverNearPickup(
driver: null == driver ? _self.driver : driver // ignore: cast_nullable_to_non_nullable
as DriverPlace,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,
  ));
}

/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$DriverPlaceCopyWith<$Res> get driver {
  
  return $DriverPlaceCopyWith<$Res>(_self.driver, (value) {
    return _then(_self.copyWith(driver: value));
  });
}/// Create a copy of DriverNearPickup
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}
}

// dart format on
