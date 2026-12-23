// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'booking.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Booking {

 String get id; BookingStatus get status; String get tripId; bool get iAmDriver; String get counterpartName; String? get counterpartPhotoId;/// Bekor qilingan kelishuvda berilmaydi.
 String? get counterpartPhone; BookedVehicle get vehicle; int get pricePerPerson; int get partySize; GeoPoint get pickup; GeoPoint get dropoff; DateTime get pickupAt;
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookingCopyWith<Booking> get copyWith => _$BookingCopyWithImpl<Booking>(this as Booking, _$identity);

  /// Serializes this Booking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Booking;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Booking&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.tripId, _this.tripId) || other.tripId == _this.tripId)&&(identical(other.iAmDriver, _this.iAmDriver) || other.iAmDriver == _this.iAmDriver)&&(identical(other.counterpartName, _this.counterpartName) || other.counterpartName == _this.counterpartName)&&(identical(other.counterpartPhotoId, _this.counterpartPhotoId) || other.counterpartPhotoId == _this.counterpartPhotoId)&&(identical(other.counterpartPhone, _this.counterpartPhone) || other.counterpartPhone == _this.counterpartPhone)&&(identical(other.vehicle, _this.vehicle) || other.vehicle == _this.vehicle)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson)&&(identical(other.partySize, _this.partySize) || other.partySize == _this.partySize)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.dropoff, _this.dropoff) || other.dropoff == _this.dropoff)&&(identical(other.pickupAt, _this.pickupAt) || other.pickupAt == _this.pickupAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Booking;
  return Object.hash(runtimeType,_this.id,_this.status,_this.tripId,_this.iAmDriver,_this.counterpartName,_this.counterpartPhotoId,_this.counterpartPhone,_this.vehicle,_this.pricePerPerson,_this.partySize,_this.pickup,_this.dropoff,_this.pickupAt);
}

@override
String toString() {
  final _this = this as Booking;
  return 'Booking(id: ${_this.id}, status: ${_this.status}, tripId: ${_this.tripId}, iAmDriver: ${_this.iAmDriver}, counterpartName: ${_this.counterpartName}, counterpartPhotoId: ${_this.counterpartPhotoId}, counterpartPhone: ${_this.counterpartPhone}, vehicle: ${_this.vehicle}, pricePerPerson: ${_this.pricePerPerson}, partySize: ${_this.partySize}, pickup: ${_this.pickup}, dropoff: ${_this.dropoff}, pickupAt: ${_this.pickupAt})';
}


}

/// @nodoc
abstract mixin class $BookingCopyWith<$Res>  {
  factory $BookingCopyWith(Booking value, $Res Function(Booking) _then) = _$BookingCopyWithImpl;
@useResult
$Res call({
 String id, BookingStatus status, String tripId, bool iAmDriver, String counterpartName, String? counterpartPhotoId, String? counterpartPhone, BookedVehicle vehicle, int pricePerPerson, int partySize, GeoPoint pickup, GeoPoint dropoff, DateTime pickupAt
});


$BookedVehicleCopyWith<$Res> get vehicle;$GeoPointCopyWith<$Res> get pickup;$GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class _$BookingCopyWithImpl<$Res>
    implements $BookingCopyWith<$Res> {
  _$BookingCopyWithImpl(this._self, this._then);

  final Booking _self;
  final $Res Function(Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? tripId = null,Object? iAmDriver = null,Object? counterpartName = null,Object? counterpartPhotoId = freezed,Object? counterpartPhone = freezed,Object? vehicle = null,Object? pricePerPerson = null,Object? partySize = null,Object? pickup = null,Object? dropoff = null,Object? pickupAt = null,}) {
  return _then(Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,iAmDriver: null == iAmDriver ? _self.iAmDriver : iAmDriver // ignore: cast_nullable_to_non_nullable
as bool,counterpartName: null == counterpartName ? _self.counterpartName : counterpartName // ignore: cast_nullable_to_non_nullable
as String,counterpartPhotoId: freezed == counterpartPhotoId ? _self.counterpartPhotoId : counterpartPhotoId // ignore: cast_nullable_to_non_nullable
as String?,counterpartPhone: freezed == counterpartPhone ? _self.counterpartPhone : counterpartPhone // ignore: cast_nullable_to_non_nullable
as String?,vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as BookedVehicle,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookedVehicleCopyWith<$Res> get vehicle {
  
  return $BookedVehicleCopyWith<$Res>(_self.vehicle, (value) {
    return _then(_self.copyWith(vehicle: value));
  });
}/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}


/// Adds pattern-matching-related methods to [Booking].
extension BookingPatterns on Booking {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Booking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Booking value)  $default,){
final _that = this;
switch (_that) {
case _Booking():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Booking value)?  $default,){
final _that = this;
switch (_that) {
case _Booking() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  BookingStatus status,  String tripId,  bool iAmDriver,  String counterpartName,  String? counterpartPhotoId,  String? counterpartPhone,  BookedVehicle vehicle,  int pricePerPerson,  int partySize,  GeoPoint pickup,  GeoPoint dropoff,  DateTime pickupAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.status,_that.tripId,_that.iAmDriver,_that.counterpartName,_that.counterpartPhotoId,_that.counterpartPhone,_that.vehicle,_that.pricePerPerson,_that.partySize,_that.pickup,_that.dropoff,_that.pickupAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  BookingStatus status,  String tripId,  bool iAmDriver,  String counterpartName,  String? counterpartPhotoId,  String? counterpartPhone,  BookedVehicle vehicle,  int pricePerPerson,  int partySize,  GeoPoint pickup,  GeoPoint dropoff,  DateTime pickupAt)  $default,) {final _that = this;
switch (_that) {
case _Booking():
return $default(_that.id,_that.status,_that.tripId,_that.iAmDriver,_that.counterpartName,_that.counterpartPhotoId,_that.counterpartPhone,_that.vehicle,_that.pricePerPerson,_that.partySize,_that.pickup,_that.dropoff,_that.pickupAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  BookingStatus status,  String tripId,  bool iAmDriver,  String counterpartName,  String? counterpartPhotoId,  String? counterpartPhone,  BookedVehicle vehicle,  int pricePerPerson,  int partySize,  GeoPoint pickup,  GeoPoint dropoff,  DateTime pickupAt)?  $default,) {final _that = this;
switch (_that) {
case _Booking() when $default != null:
return $default(_that.id,_that.status,_that.tripId,_that.iAmDriver,_that.counterpartName,_that.counterpartPhotoId,_that.counterpartPhone,_that.vehicle,_that.pricePerPerson,_that.partySize,_that.pickup,_that.dropoff,_that.pickupAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Booking extends Booking {
  const _Booking({required this.id, required this.status, required this.tripId, required this.iAmDriver, required this.counterpartName, required this.counterpartPhotoId, required this.counterpartPhone, required this.vehicle, required this.pricePerPerson, required this.partySize, required this.pickup, required this.dropoff, required this.pickupAt}): super._();
  factory _Booking.fromJson(Map<String, dynamic> json) => _$BookingFromJson(json);

@override final  String id;
@override final  BookingStatus status;
@override final  String tripId;
@override final  bool iAmDriver;
@override final  String counterpartName;
@override final  String? counterpartPhotoId;
/// Bekor qilingan kelishuvda berilmaydi.
@override final  String? counterpartPhone;
@override final  BookedVehicle vehicle;
@override final  int pricePerPerson;
@override final  int partySize;
@override final  GeoPoint pickup;
@override final  GeoPoint dropoff;
@override final  DateTime pickupAt;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookingCopyWith<_Booking> get copyWith => __$BookingCopyWithImpl<_Booking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookingToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Booking&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.tripId, tripId) || other.tripId == tripId)&&(identical(other.iAmDriver, iAmDriver) || other.iAmDriver == iAmDriver)&&(identical(other.counterpartName, counterpartName) || other.counterpartName == counterpartName)&&(identical(other.counterpartPhotoId, counterpartPhotoId) || other.counterpartPhotoId == counterpartPhotoId)&&(identical(other.counterpartPhone, counterpartPhone) || other.counterpartPhone == counterpartPhone)&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson)&&(identical(other.partySize, partySize) || other.partySize == partySize)&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.dropoff, dropoff) || other.dropoff == dropoff)&&(identical(other.pickupAt, pickupAt) || other.pickupAt == pickupAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,tripId,iAmDriver,counterpartName,counterpartPhotoId,counterpartPhone,vehicle,pricePerPerson,partySize,pickup,dropoff,pickupAt);
}

@override
String toString() {
    return 'Booking(id: $id, status: $status, tripId: $tripId, iAmDriver: $iAmDriver, counterpartName: $counterpartName, counterpartPhotoId: $counterpartPhotoId, counterpartPhone: $counterpartPhone, vehicle: $vehicle, pricePerPerson: $pricePerPerson, partySize: $partySize, pickup: $pickup, dropoff: $dropoff, pickupAt: $pickupAt)';
}


}

/// @nodoc
abstract mixin class _$BookingCopyWith<$Res> implements $BookingCopyWith<$Res> {
  factory _$BookingCopyWith(_Booking value, $Res Function(_Booking) _then) = __$BookingCopyWithImpl;
@override @useResult
$Res call({
 String id, BookingStatus status, String tripId, bool iAmDriver, String counterpartName, String? counterpartPhotoId, String? counterpartPhone, BookedVehicle vehicle, int pricePerPerson, int partySize, GeoPoint pickup, GeoPoint dropoff, DateTime pickupAt
});


@override $BookedVehicleCopyWith<$Res> get vehicle;@override $GeoPointCopyWith<$Res> get pickup;@override $GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class __$BookingCopyWithImpl<$Res>
    implements _$BookingCopyWith<$Res> {
  __$BookingCopyWithImpl(this._self, this._then);

  final _Booking _self;
  final $Res Function(_Booking) _then;

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? tripId = null,Object? iAmDriver = null,Object? counterpartName = null,Object? counterpartPhotoId = freezed,Object? counterpartPhone = freezed,Object? vehicle = null,Object? pricePerPerson = null,Object? partySize = null,Object? pickup = null,Object? dropoff = null,Object? pickupAt = null,}) {
  return _then(_Booking(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as BookingStatus,tripId: null == tripId ? _self.tripId : tripId // ignore: cast_nullable_to_non_nullable
as String,iAmDriver: null == iAmDriver ? _self.iAmDriver : iAmDriver // ignore: cast_nullable_to_non_nullable
as bool,counterpartName: null == counterpartName ? _self.counterpartName : counterpartName // ignore: cast_nullable_to_non_nullable
as String,counterpartPhotoId: freezed == counterpartPhotoId ? _self.counterpartPhotoId : counterpartPhotoId // ignore: cast_nullable_to_non_nullable
as String?,counterpartPhone: freezed == counterpartPhone ? _self.counterpartPhone : counterpartPhone // ignore: cast_nullable_to_non_nullable
as String?,vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as BookedVehicle,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$BookedVehicleCopyWith<$Res> get vehicle {
  
  return $BookedVehicleCopyWith<$Res>(_self.vehicle, (value) {
    return _then(_self.copyWith(vehicle: value));
  });
}/// Create a copy of Booking
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of Booking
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
mixin _$BookedVehicle {

 String get model; String get color; String get plate;
/// Create a copy of BookedVehicle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$BookedVehicleCopyWith<BookedVehicle> get copyWith => _$BookedVehicleCopyWithImpl<BookedVehicle>(this as BookedVehicle, _$identity);

  /// Serializes this BookedVehicle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as BookedVehicle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is BookedVehicle&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.plate, _this.plate) || other.plate == _this.plate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as BookedVehicle;
  return Object.hash(runtimeType,_this.model,_this.color,_this.plate);
}

@override
String toString() {
  final _this = this as BookedVehicle;
  return 'BookedVehicle(model: ${_this.model}, color: ${_this.color}, plate: ${_this.plate})';
}


}

/// @nodoc
abstract mixin class $BookedVehicleCopyWith<$Res>  {
  factory $BookedVehicleCopyWith(BookedVehicle value, $Res Function(BookedVehicle) _then) = _$BookedVehicleCopyWithImpl;
@useResult
$Res call({
 String model, String color, String plate
});




}
/// @nodoc
class _$BookedVehicleCopyWithImpl<$Res>
    implements $BookedVehicleCopyWith<$Res> {
  _$BookedVehicleCopyWithImpl(this._self, this._then);

  final BookedVehicle _self;
  final $Res Function(BookedVehicle) _then;

/// Create a copy of BookedVehicle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? model = null,Object? color = null,Object? plate = null,}) {
  return _then(BookedVehicle(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,plate: null == plate ? _self.plate : plate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [BookedVehicle].
extension BookedVehiclePatterns on BookedVehicle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _BookedVehicle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _BookedVehicle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _BookedVehicle value)  $default,){
final _that = this;
switch (_that) {
case _BookedVehicle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _BookedVehicle value)?  $default,){
final _that = this;
switch (_that) {
case _BookedVehicle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String model,  String color,  String plate)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _BookedVehicle() when $default != null:
return $default(_that.model,_that.color,_that.plate);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String model,  String color,  String plate)  $default,) {final _that = this;
switch (_that) {
case _BookedVehicle():
return $default(_that.model,_that.color,_that.plate);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String model,  String color,  String plate)?  $default,) {final _that = this;
switch (_that) {
case _BookedVehicle() when $default != null:
return $default(_that.model,_that.color,_that.plate);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _BookedVehicle implements BookedVehicle {
  const _BookedVehicle({required this.model, required this.color, required this.plate});
  factory _BookedVehicle.fromJson(Map<String, dynamic> json) => _$BookedVehicleFromJson(json);

@override final  String model;
@override final  String color;
@override final  String plate;

/// Create a copy of BookedVehicle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$BookedVehicleCopyWith<_BookedVehicle> get copyWith => __$BookedVehicleCopyWithImpl<_BookedVehicle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$BookedVehicleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _BookedVehicle&&(identical(other.model, model) || other.model == model)&&(identical(other.color, color) || other.color == color)&&(identical(other.plate, plate) || other.plate == plate));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,model,color,plate);
}

@override
String toString() {
    return 'BookedVehicle(model: $model, color: $color, plate: $plate)';
}


}

/// @nodoc
abstract mixin class _$BookedVehicleCopyWith<$Res> implements $BookedVehicleCopyWith<$Res> {
  factory _$BookedVehicleCopyWith(_BookedVehicle value, $Res Function(_BookedVehicle) _then) = __$BookedVehicleCopyWithImpl;
@override @useResult
$Res call({
 String model, String color, String plate
});




}
/// @nodoc
class __$BookedVehicleCopyWithImpl<$Res>
    implements _$BookedVehicleCopyWith<$Res> {
  __$BookedVehicleCopyWithImpl(this._self, this._then);

  final _BookedVehicle _self;
  final $Res Function(_BookedVehicle) _then;

/// Create a copy of BookedVehicle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? model = null,Object? color = null,Object? plate = null,}) {
  return _then(_BookedVehicle(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,plate: null == plate ? _self.plate : plate // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
