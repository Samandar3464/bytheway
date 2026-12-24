// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'trip.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Trip {

 String get id; TripStatus get status; GeoPoint get start; GeoPoint get end; DateTime get departAt; int get seats; double get radiusKm; int get pricePerPerson; int get distanceMeters;
/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TripCopyWith<Trip> get copyWith => _$TripCopyWithImpl<Trip>(this as Trip, _$identity);

  /// Serializes this Trip to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Trip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Trip&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.departAt, _this.departAt) || other.departAt == _this.departAt)&&(identical(other.seats, _this.seats) || other.seats == _this.seats)&&(identical(other.radiusKm, _this.radiusKm) || other.radiusKm == _this.radiusKm)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson)&&(identical(other.distanceMeters, _this.distanceMeters) || other.distanceMeters == _this.distanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Trip;
  return Object.hash(runtimeType,_this.id,_this.status,_this.start,_this.end,_this.departAt,_this.seats,_this.radiusKm,_this.pricePerPerson,_this.distanceMeters);
}

@override
String toString() {
  final _this = this as Trip;
  return 'Trip(id: ${_this.id}, status: ${_this.status}, start: ${_this.start}, end: ${_this.end}, departAt: ${_this.departAt}, seats: ${_this.seats}, radiusKm: ${_this.radiusKm}, pricePerPerson: ${_this.pricePerPerson}, distanceMeters: ${_this.distanceMeters})';
}


}

/// @nodoc
abstract mixin class $TripCopyWith<$Res>  {
  factory $TripCopyWith(Trip value, $Res Function(Trip) _then) = _$TripCopyWithImpl;
@useResult
$Res call({
 String id, TripStatus status, GeoPoint start, GeoPoint end, DateTime departAt, int seats, double radiusKm, int pricePerPerson, int distanceMeters
});


$GeoPointCopyWith<$Res> get start;$GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class _$TripCopyWithImpl<$Res>
    implements $TripCopyWith<$Res> {
  _$TripCopyWithImpl(this._self, this._then);

  final Trip _self;
  final $Res Function(Trip) _then;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? start = null,Object? end = null,Object? departAt = null,Object? seats = null,Object? radiusKm = null,Object? pricePerPerson = null,Object? distanceMeters = null,}) {
  return _then(Trip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TripStatus,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get end {
  
  return $GeoPointCopyWith<$Res>(_self.end, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}


/// Adds pattern-matching-related methods to [Trip].
extension TripPatterns on Trip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Trip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Trip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Trip value)  $default,){
final _that = this;
switch (_that) {
case _Trip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Trip value)?  $default,){
final _that = this;
switch (_that) {
case _Trip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  TripStatus status,  GeoPoint start,  GeoPoint end,  DateTime departAt,  int seats,  double radiusKm,  int pricePerPerson,  int distanceMeters)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Trip() when $default != null:
return $default(_that.id,_that.status,_that.start,_that.end,_that.departAt,_that.seats,_that.radiusKm,_that.pricePerPerson,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  TripStatus status,  GeoPoint start,  GeoPoint end,  DateTime departAt,  int seats,  double radiusKm,  int pricePerPerson,  int distanceMeters)  $default,) {final _that = this;
switch (_that) {
case _Trip():
return $default(_that.id,_that.status,_that.start,_that.end,_that.departAt,_that.seats,_that.radiusKm,_that.pricePerPerson,_that.distanceMeters);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  TripStatus status,  GeoPoint start,  GeoPoint end,  DateTime departAt,  int seats,  double radiusKm,  int pricePerPerson,  int distanceMeters)?  $default,) {final _that = this;
switch (_that) {
case _Trip() when $default != null:
return $default(_that.id,_that.status,_that.start,_that.end,_that.departAt,_that.seats,_that.radiusKm,_that.pricePerPerson,_that.distanceMeters);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Trip extends Trip {
  const _Trip({required this.id, required this.status, required this.start, required this.end, required this.departAt, required this.seats, required this.radiusKm, required this.pricePerPerson, required this.distanceMeters}): super._();
  factory _Trip.fromJson(Map<String, dynamic> json) => _$TripFromJson(json);

@override final  String id;
@override final  TripStatus status;
@override final  GeoPoint start;
@override final  GeoPoint end;
@override final  DateTime departAt;
@override final  int seats;
@override final  double radiusKm;
@override final  int pricePerPerson;
@override final  int distanceMeters;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TripCopyWith<_Trip> get copyWith => __$TripCopyWithImpl<_Trip>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TripToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Trip&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.departAt, departAt) || other.departAt == departAt)&&(identical(other.seats, seats) || other.seats == seats)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson)&&(identical(other.distanceMeters, distanceMeters) || other.distanceMeters == distanceMeters));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,start,end,departAt,seats,radiusKm,pricePerPerson,distanceMeters);
}

@override
String toString() {
    return 'Trip(id: $id, status: $status, start: $start, end: $end, departAt: $departAt, seats: $seats, radiusKm: $radiusKm, pricePerPerson: $pricePerPerson, distanceMeters: $distanceMeters)';
}


}

/// @nodoc
abstract mixin class _$TripCopyWith<$Res> implements $TripCopyWith<$Res> {
  factory _$TripCopyWith(_Trip value, $Res Function(_Trip) _then) = __$TripCopyWithImpl;
@override @useResult
$Res call({
 String id, TripStatus status, GeoPoint start, GeoPoint end, DateTime departAt, int seats, double radiusKm, int pricePerPerson, int distanceMeters
});


@override $GeoPointCopyWith<$Res> get start;@override $GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class __$TripCopyWithImpl<$Res>
    implements _$TripCopyWith<$Res> {
  __$TripCopyWithImpl(this._self, this._then);

  final _Trip _self;
  final $Res Function(_Trip) _then;

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? start = null,Object? end = null,Object? departAt = null,Object? seats = null,Object? radiusKm = null,Object? pricePerPerson = null,Object? distanceMeters = null,}) {
  return _then(_Trip(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TripStatus,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,distanceMeters: null == distanceMeters ? _self.distanceMeters : distanceMeters // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of Trip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get end {
  
  return $GeoPointCopyWith<$Res>(_self.end, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}

/// @nodoc
mixin _$NewTrip {

 GeoPoint get start; GeoPoint get end; DateTime get departAt; int get seats; double get radiusKm; int get pricePerPerson;
/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewTripCopyWith<NewTrip> get copyWith => _$NewTripCopyWithImpl<NewTrip>(this as NewTrip, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewTrip;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewTrip&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.departAt, _this.departAt) || other.departAt == _this.departAt)&&(identical(other.seats, _this.seats) || other.seats == _this.seats)&&(identical(other.radiusKm, _this.radiusKm) || other.radiusKm == _this.radiusKm)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson));
}


@override
int get hashCode {
  final _this = this as NewTrip;
  return Object.hash(runtimeType,_this.start,_this.end,_this.departAt,_this.seats,_this.radiusKm,_this.pricePerPerson);
}

@override
String toString() {
  final _this = this as NewTrip;
  return 'NewTrip(start: ${_this.start}, end: ${_this.end}, departAt: ${_this.departAt}, seats: ${_this.seats}, radiusKm: ${_this.radiusKm}, pricePerPerson: ${_this.pricePerPerson})';
}


}

/// @nodoc
abstract mixin class $NewTripCopyWith<$Res>  {
  factory $NewTripCopyWith(NewTrip value, $Res Function(NewTrip) _then) = _$NewTripCopyWithImpl;
@useResult
$Res call({
 GeoPoint start, GeoPoint end, DateTime departAt, int seats, double radiusKm, int pricePerPerson
});


$GeoPointCopyWith<$Res> get start;$GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class _$NewTripCopyWithImpl<$Res>
    implements $NewTripCopyWith<$Res> {
  _$NewTripCopyWithImpl(this._self, this._then);

  final NewTrip _self;
  final $Res Function(NewTrip) _then;

/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? start = null,Object? end = null,Object? departAt = null,Object? seats = null,Object? radiusKm = null,Object? pricePerPerson = null,}) {
  return _then(NewTrip(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get end {
  
  return $GeoPointCopyWith<$Res>(_self.end, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}


/// Adds pattern-matching-related methods to [NewTrip].
extension NewTripPatterns on NewTrip {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewTrip value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewTrip() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewTrip value)  $default,){
final _that = this;
switch (_that) {
case _NewTrip():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewTrip value)?  $default,){
final _that = this;
switch (_that) {
case _NewTrip() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( GeoPoint start,  GeoPoint end,  DateTime departAt,  int seats,  double radiusKm,  int pricePerPerson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewTrip() when $default != null:
return $default(_that.start,_that.end,_that.departAt,_that.seats,_that.radiusKm,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( GeoPoint start,  GeoPoint end,  DateTime departAt,  int seats,  double radiusKm,  int pricePerPerson)  $default,) {final _that = this;
switch (_that) {
case _NewTrip():
return $default(_that.start,_that.end,_that.departAt,_that.seats,_that.radiusKm,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( GeoPoint start,  GeoPoint end,  DateTime departAt,  int seats,  double radiusKm,  int pricePerPerson)?  $default,) {final _that = this;
switch (_that) {
case _NewTrip() when $default != null:
return $default(_that.start,_that.end,_that.departAt,_that.seats,_that.radiusKm,_that.pricePerPerson);case _:
  return null;

}
}

}

/// @nodoc


class _NewTrip implements NewTrip {
  const _NewTrip({required this.start, required this.end, required this.departAt, required this.seats, required this.radiusKm, required this.pricePerPerson});
  

@override final  GeoPoint start;
@override final  GeoPoint end;
@override final  DateTime departAt;
@override final  int seats;
@override final  double radiusKm;
@override final  int pricePerPerson;

/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewTripCopyWith<_NewTrip> get copyWith => __$NewTripCopyWithImpl<_NewTrip>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewTrip&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.departAt, departAt) || other.departAt == departAt)&&(identical(other.seats, seats) || other.seats == seats)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson));
}


@override
int get hashCode {
    return Object.hash(runtimeType,start,end,departAt,seats,radiusKm,pricePerPerson);
}

@override
String toString() {
    return 'NewTrip(start: $start, end: $end, departAt: $departAt, seats: $seats, radiusKm: $radiusKm, pricePerPerson: $pricePerPerson)';
}


}

/// @nodoc
abstract mixin class _$NewTripCopyWith<$Res> implements $NewTripCopyWith<$Res> {
  factory _$NewTripCopyWith(_NewTrip value, $Res Function(_NewTrip) _then) = __$NewTripCopyWithImpl;
@override @useResult
$Res call({
 GeoPoint start, GeoPoint end, DateTime departAt, int seats, double radiusKm, int pricePerPerson
});


@override $GeoPointCopyWith<$Res> get start;@override $GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class __$NewTripCopyWithImpl<$Res>
    implements _$NewTripCopyWith<$Res> {
  __$NewTripCopyWithImpl(this._self, this._then);

  final _NewTrip _self;
  final $Res Function(_NewTrip) _then;

/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? start = null,Object? end = null,Object? departAt = null,Object? seats = null,Object? radiusKm = null,Object? pricePerPerson = null,}) {
  return _then(_NewTrip(
start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,departAt: null == departAt ? _self.departAt : departAt // ignore: cast_nullable_to_non_nullable
as DateTime,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of NewTrip
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get end {
  
  return $GeoPointCopyWith<$Res>(_self.end, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}

// dart format on
