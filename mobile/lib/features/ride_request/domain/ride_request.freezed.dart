// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ride_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RideRequest {

 String get id; RideRequestStatus get status; GeoPoint get pickup; GeoPoint get dropoff; DateTime get departAt;/// Shu vaqtgacha haydovchilarga ko'rinadi.
 DateTime get expiresAt; int get partySize; int get pricePerPerson;
/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RideRequestCopyWith<RideRequest> get copyWith => _$RideRequestCopyWithImpl<RideRequest>(this as RideRequest, _$identity);

  /// Serializes this RideRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RideRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RideRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.dropoff, _this.dropoff) || other.dropoff == _this.dropoff)&&(identical(other.departAt, _this.departAt) || other.departAt == _this.departAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt)&&(identical(other.partySize, _this.partySize) || other.partySize == _this.partySize)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RideRequest;
  return Object.hash(runtimeType,_this.id,_this.status,_this.pickup,_this.dropoff,_this.departAt,_this.expiresAt,_this.partySize,_this.pricePerPerson);
}

@override
String toString() {
  final _this = this as RideRequest;
  return 'RideRequest(id: ${_this.id}, status: ${_this.status}, pickup: ${_this.pickup}, dropoff: ${_this.dropoff}, departAt: ${_this.departAt}, expiresAt: ${_this.expiresAt}, partySize: ${_this.partySize}, pricePerPerson: ${_this.pricePerPerson})';
}


}

/// @nodoc
abstract mixin class $RideRequestCopyWith<$Res>  {
  factory $RideRequestCopyWith(RideRequest value, $Res Function(RideRequest) _then) = _$RideRequestCopyWithImpl;
@useResult
$Res call({
 String id, RideRequestStatus status, GeoPoint pickup, GeoPoint dropoff, DateTime departAt, DateTime expiresAt, int partySize, int pricePerPerson
});


$GeoPointCopyWith<$Res> get pickup;$GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class _$RideRequestCopyWithImpl<$Res>
    implements $RideRequestCopyWith<$Res> {
  _$RideRequestCopyWithImpl(this._self, this._then);

  final RideRequest _self;
  final $Res Function(RideRequest) _then;

/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? pickup = null,Object? dropoff = null,Object? departAt = null,Object? expiresAt = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(RideRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RideRequestStatus,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}


/// Adds pattern-matching-related methods to [RideRequest].
extension RideRequestPatterns on RideRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RideRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RideRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RideRequest value)  $default,){
final _that = this;
switch (_that) {
case _RideRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RideRequest value)?  $default,){
final _that = this;
switch (_that) {
case _RideRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  RideRequestStatus status,  GeoPoint pickup,  GeoPoint dropoff,  DateTime departAt,  DateTime expiresAt,  int partySize,  int pricePerPerson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RideRequest() when $default != null:
return $default(_that.id,_that.status,_that.pickup,_that.dropoff,_that.departAt,_that.expiresAt,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  RideRequestStatus status,  GeoPoint pickup,  GeoPoint dropoff,  DateTime departAt,  DateTime expiresAt,  int partySize,  int pricePerPerson)  $default,) {final _that = this;
switch (_that) {
case _RideRequest():
return $default(_that.id,_that.status,_that.pickup,_that.dropoff,_that.departAt,_that.expiresAt,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  RideRequestStatus status,  GeoPoint pickup,  GeoPoint dropoff,  DateTime departAt,  DateTime expiresAt,  int partySize,  int pricePerPerson)?  $default,) {final _that = this;
switch (_that) {
case _RideRequest() when $default != null:
return $default(_that.id,_that.status,_that.pickup,_that.dropoff,_that.departAt,_that.expiresAt,_that.partySize,_that.pricePerPerson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RideRequest implements RideRequest {
  const _RideRequest({required this.id, required this.status, required this.pickup, required this.dropoff, required this.departAt, required this.expiresAt, required this.partySize, required this.pricePerPerson});
  factory _RideRequest.fromJson(Map<String, dynamic> json) => _$RideRequestFromJson(json);

@override final  String id;
@override final  RideRequestStatus status;
@override final  GeoPoint pickup;
@override final  GeoPoint dropoff;
@override final  DateTime departAt;
/// Shu vaqtgacha haydovchilarga ko'rinadi.
@override final  DateTime expiresAt;
@override final  int partySize;
@override final  int pricePerPerson;

/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RideRequestCopyWith<_RideRequest> get copyWith => __$RideRequestCopyWithImpl<_RideRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RideRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RideRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.dropoff, dropoff) || other.dropoff == dropoff)&&(identical(other.departAt, departAt) || other.departAt == departAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt)&&(identical(other.partySize, partySize) || other.partySize == partySize)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,pickup,dropoff,departAt,expiresAt,partySize,pricePerPerson);
}

@override
String toString() {
    return 'RideRequest(id: $id, status: $status, pickup: $pickup, dropoff: $dropoff, departAt: $departAt, expiresAt: $expiresAt, partySize: $partySize, pricePerPerson: $pricePerPerson)';
}


}

/// @nodoc
abstract mixin class _$RideRequestCopyWith<$Res> implements $RideRequestCopyWith<$Res> {
  factory _$RideRequestCopyWith(_RideRequest value, $Res Function(_RideRequest) _then) = __$RideRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, RideRequestStatus status, GeoPoint pickup, GeoPoint dropoff, DateTime departAt, DateTime expiresAt, int partySize, int pricePerPerson
});


@override $GeoPointCopyWith<$Res> get pickup;@override $GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class __$RideRequestCopyWithImpl<$Res>
    implements _$RideRequestCopyWith<$Res> {
  __$RideRequestCopyWithImpl(this._self, this._then);

  final _RideRequest _self;
  final $Res Function(_RideRequest) _then;

/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? pickup = null,Object? dropoff = null,Object? departAt = null,Object? expiresAt = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(_RideRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as RideRequestStatus,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of RideRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}

/// @nodoc
mixin _$NewRideRequest {

 GeoPoint get pickup; GeoPoint get dropoff; DateTime get departAt; int get partySize; int get pricePerPerson;
/// Create a copy of NewRideRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewRideRequestCopyWith<NewRideRequest> get copyWith => _$NewRideRequestCopyWithImpl<NewRideRequest>(this as NewRideRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewRideRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewRideRequest&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.dropoff, _this.dropoff) || other.dropoff == _this.dropoff)&&(identical(other.departAt, _this.departAt) || other.departAt == _this.departAt)&&(identical(other.partySize, _this.partySize) || other.partySize == _this.partySize)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson));
}


@override
int get hashCode {
  final _this = this as NewRideRequest;
  return Object.hash(runtimeType,_this.pickup,_this.dropoff,_this.departAt,_this.partySize,_this.pricePerPerson);
}

@override
String toString() {
  final _this = this as NewRideRequest;
  return 'NewRideRequest(pickup: ${_this.pickup}, dropoff: ${_this.dropoff}, departAt: ${_this.departAt}, partySize: ${_this.partySize}, pricePerPerson: ${_this.pricePerPerson})';
}


}

/// @nodoc
abstract mixin class $NewRideRequestCopyWith<$Res>  {
  factory $NewRideRequestCopyWith(NewRideRequest value, $Res Function(NewRideRequest) _then) = _$NewRideRequestCopyWithImpl;
@useResult
$Res call({
 GeoPoint pickup, GeoPoint dropoff, DateTime departAt, int partySize, int pricePerPerson
});


$GeoPointCopyWith<$Res> get pickup;$GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class _$NewRideRequestCopyWithImpl<$Res>
    implements $NewRideRequestCopyWith<$Res> {
  _$NewRideRequestCopyWithImpl(this._self, this._then);

  final NewRideRequest _self;
  final $Res Function(NewRideRequest) _then;

/// Create a copy of NewRideRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pickup = null,Object? dropoff = null,Object? departAt = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(NewRideRequest(
pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of NewRideRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of NewRideRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}


/// Adds pattern-matching-related methods to [NewRideRequest].
extension NewRideRequestPatterns on NewRideRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewRideRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewRideRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewRideRequest value)  $default,){
final _that = this;
switch (_that) {
case _NewRideRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewRideRequest value)?  $default,){
final _that = this;
switch (_that) {
case _NewRideRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GeoPoint pickup,  GeoPoint dropoff,  DateTime departAt,  int partySize,  int pricePerPerson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewRideRequest() when $default != null:
return $default(_that.pickup,_that.dropoff,_that.departAt,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GeoPoint pickup,  GeoPoint dropoff,  DateTime departAt,  int partySize,  int pricePerPerson)  $default,) {final _that = this;
switch (_that) {
case _NewRideRequest():
return $default(_that.pickup,_that.dropoff,_that.departAt,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GeoPoint pickup,  GeoPoint dropoff,  DateTime departAt,  int partySize,  int pricePerPerson)?  $default,) {final _that = this;
switch (_that) {
case _NewRideRequest() when $default != null:
return $default(_that.pickup,_that.dropoff,_that.departAt,_that.partySize,_that.pricePerPerson);case _:
  return null;

}
}

}

/// @nodoc


class _NewRideRequest implements NewRideRequest {
  const _NewRideRequest({required this.pickup, required this.dropoff, required this.departAt, required this.partySize, required this.pricePerPerson});
  

@override final  GeoPoint pickup;
@override final  GeoPoint dropoff;
@override final  DateTime departAt;
@override final  int partySize;
@override final  int pricePerPerson;

/// Create a copy of NewRideRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewRideRequestCopyWith<_NewRideRequest> get copyWith => __$NewRideRequestCopyWithImpl<_NewRideRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewRideRequest&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.dropoff, dropoff) || other.dropoff == dropoff)&&(identical(other.departAt, departAt) || other.departAt == departAt)&&(identical(other.partySize, partySize) || other.partySize == partySize)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson));
}


@override
int get hashCode {
    return Object.hash(runtimeType,pickup,dropoff,departAt,partySize,pricePerPerson);
}

@override
String toString() {
    return 'NewRideRequest(pickup: $pickup, dropoff: $dropoff, departAt: $departAt, partySize: $partySize, pricePerPerson: $pricePerPerson)';
}


}

/// @nodoc
abstract mixin class _$NewRideRequestCopyWith<$Res> implements $NewRideRequestCopyWith<$Res> {
  factory _$NewRideRequestCopyWith(_NewRideRequest value, $Res Function(_NewRideRequest) _then) = __$NewRideRequestCopyWithImpl;
@override @useResult
$Res call({
 GeoPoint pickup, GeoPoint dropoff, DateTime departAt, int partySize, int pricePerPerson
});


@override $GeoPointCopyWith<$Res> get pickup;@override $GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class __$NewRideRequestCopyWithImpl<$Res>
    implements _$NewRideRequestCopyWith<$Res> {
  __$NewRideRequestCopyWithImpl(this._self, this._then);

  final _NewRideRequest _self;
  final $Res Function(_NewRideRequest) _then;

/// Create a copy of NewRideRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pickup = null,Object? dropoff = null,Object? departAt = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(_NewRideRequest(
pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of NewRideRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of NewRideRequest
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
