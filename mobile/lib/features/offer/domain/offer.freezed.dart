// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'offer.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Offer {

 String get id; OfferStatus get status; bool get iAmDriver; bool get proposedByMe; String get counterpartName; String? get counterpartPhotoId; int get pricePerPerson; int get partySize; GeoPoint get pickup; GeoPoint get dropoff; DateTime get pickupAt; DateTime get expiresAt;
/// Create a copy of Offer
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$OfferCopyWith<Offer> get copyWith => _$OfferCopyWithImpl<Offer>(this as Offer, _$identity);

  /// Serializes this Offer to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Offer;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Offer&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.iAmDriver, _this.iAmDriver) || other.iAmDriver == _this.iAmDriver)&&(identical(other.proposedByMe, _this.proposedByMe) || other.proposedByMe == _this.proposedByMe)&&(identical(other.counterpartName, _this.counterpartName) || other.counterpartName == _this.counterpartName)&&(identical(other.counterpartPhotoId, _this.counterpartPhotoId) || other.counterpartPhotoId == _this.counterpartPhotoId)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson)&&(identical(other.partySize, _this.partySize) || other.partySize == _this.partySize)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.dropoff, _this.dropoff) || other.dropoff == _this.dropoff)&&(identical(other.pickupAt, _this.pickupAt) || other.pickupAt == _this.pickupAt)&&(identical(other.expiresAt, _this.expiresAt) || other.expiresAt == _this.expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Offer;
  return Object.hash(runtimeType,_this.id,_this.status,_this.iAmDriver,_this.proposedByMe,_this.counterpartName,_this.counterpartPhotoId,_this.pricePerPerson,_this.partySize,_this.pickup,_this.dropoff,_this.pickupAt,_this.expiresAt);
}

@override
String toString() {
  final _this = this as Offer;
  return 'Offer(id: ${_this.id}, status: ${_this.status}, iAmDriver: ${_this.iAmDriver}, proposedByMe: ${_this.proposedByMe}, counterpartName: ${_this.counterpartName}, counterpartPhotoId: ${_this.counterpartPhotoId}, pricePerPerson: ${_this.pricePerPerson}, partySize: ${_this.partySize}, pickup: ${_this.pickup}, dropoff: ${_this.dropoff}, pickupAt: ${_this.pickupAt}, expiresAt: ${_this.expiresAt})';
}


}

/// @nodoc
abstract mixin class $OfferCopyWith<$Res>  {
  factory $OfferCopyWith(Offer value, $Res Function(Offer) _then) = _$OfferCopyWithImpl;
@useResult
$Res call({
 String id, OfferStatus status, bool iAmDriver, bool proposedByMe, String counterpartName, String? counterpartPhotoId, int pricePerPerson, int partySize, GeoPoint pickup, GeoPoint dropoff, DateTime pickupAt, DateTime expiresAt
});


$GeoPointCopyWith<$Res> get pickup;$GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class _$OfferCopyWithImpl<$Res>
    implements $OfferCopyWith<$Res> {
  _$OfferCopyWithImpl(this._self, this._then);

  final Offer _self;
  final $Res Function(Offer) _then;

/// Create a copy of Offer
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? status = null,Object? iAmDriver = null,Object? proposedByMe = null,Object? counterpartName = null,Object? counterpartPhotoId = freezed,Object? pricePerPerson = null,Object? partySize = null,Object? pickup = null,Object? dropoff = null,Object? pickupAt = null,Object? expiresAt = null,}) {
  return _then(Offer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OfferStatus,iAmDriver: null == iAmDriver ? _self.iAmDriver : iAmDriver // ignore: cast_nullable_to_non_nullable
as bool,proposedByMe: null == proposedByMe ? _self.proposedByMe : proposedByMe // ignore: cast_nullable_to_non_nullable
as bool,counterpartName: null == counterpartName ? _self.counterpartName : counterpartName // ignore: cast_nullable_to_non_nullable
as String,counterpartPhotoId: freezed == counterpartPhotoId ? _self.counterpartPhotoId : counterpartPhotoId // ignore: cast_nullable_to_non_nullable
as String?,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}
/// Create a copy of Offer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of Offer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}


/// Adds pattern-matching-related methods to [Offer].
extension OfferPatterns on Offer {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Offer value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Offer() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Offer value)  $default,){
final _that = this;
switch (_that) {
case _Offer():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Offer value)?  $default,){
final _that = this;
switch (_that) {
case _Offer() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  OfferStatus status,  bool iAmDriver,  bool proposedByMe,  String counterpartName,  String? counterpartPhotoId,  int pricePerPerson,  int partySize,  GeoPoint pickup,  GeoPoint dropoff,  DateTime pickupAt,  DateTime expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Offer() when $default != null:
return $default(_that.id,_that.status,_that.iAmDriver,_that.proposedByMe,_that.counterpartName,_that.counterpartPhotoId,_that.pricePerPerson,_that.partySize,_that.pickup,_that.dropoff,_that.pickupAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  OfferStatus status,  bool iAmDriver,  bool proposedByMe,  String counterpartName,  String? counterpartPhotoId,  int pricePerPerson,  int partySize,  GeoPoint pickup,  GeoPoint dropoff,  DateTime pickupAt,  DateTime expiresAt)  $default,) {final _that = this;
switch (_that) {
case _Offer():
return $default(_that.id,_that.status,_that.iAmDriver,_that.proposedByMe,_that.counterpartName,_that.counterpartPhotoId,_that.pricePerPerson,_that.partySize,_that.pickup,_that.dropoff,_that.pickupAt,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  OfferStatus status,  bool iAmDriver,  bool proposedByMe,  String counterpartName,  String? counterpartPhotoId,  int pricePerPerson,  int partySize,  GeoPoint pickup,  GeoPoint dropoff,  DateTime pickupAt,  DateTime expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _Offer() when $default != null:
return $default(_that.id,_that.status,_that.iAmDriver,_that.proposedByMe,_that.counterpartName,_that.counterpartPhotoId,_that.pricePerPerson,_that.partySize,_that.pickup,_that.dropoff,_that.pickupAt,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Offer implements Offer {
  const _Offer({required this.id, required this.status, required this.iAmDriver, required this.proposedByMe, required this.counterpartName, required this.counterpartPhotoId, required this.pricePerPerson, required this.partySize, required this.pickup, required this.dropoff, required this.pickupAt, required this.expiresAt});
  factory _Offer.fromJson(Map<String, dynamic> json) => _$OfferFromJson(json);

@override final  String id;
@override final  OfferStatus status;
@override final  bool iAmDriver;
@override final  bool proposedByMe;
@override final  String counterpartName;
@override final  String? counterpartPhotoId;
@override final  int pricePerPerson;
@override final  int partySize;
@override final  GeoPoint pickup;
@override final  GeoPoint dropoff;
@override final  DateTime pickupAt;
@override final  DateTime expiresAt;

/// Create a copy of Offer
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$OfferCopyWith<_Offer> get copyWith => __$OfferCopyWithImpl<_Offer>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$OfferToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Offer&&(identical(other.id, id) || other.id == id)&&(identical(other.status, status) || other.status == status)&&(identical(other.iAmDriver, iAmDriver) || other.iAmDriver == iAmDriver)&&(identical(other.proposedByMe, proposedByMe) || other.proposedByMe == proposedByMe)&&(identical(other.counterpartName, counterpartName) || other.counterpartName == counterpartName)&&(identical(other.counterpartPhotoId, counterpartPhotoId) || other.counterpartPhotoId == counterpartPhotoId)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson)&&(identical(other.partySize, partySize) || other.partySize == partySize)&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.dropoff, dropoff) || other.dropoff == dropoff)&&(identical(other.pickupAt, pickupAt) || other.pickupAt == pickupAt)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,status,iAmDriver,proposedByMe,counterpartName,counterpartPhotoId,pricePerPerson,partySize,pickup,dropoff,pickupAt,expiresAt);
}

@override
String toString() {
    return 'Offer(id: $id, status: $status, iAmDriver: $iAmDriver, proposedByMe: $proposedByMe, counterpartName: $counterpartName, counterpartPhotoId: $counterpartPhotoId, pricePerPerson: $pricePerPerson, partySize: $partySize, pickup: $pickup, dropoff: $dropoff, pickupAt: $pickupAt, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$OfferCopyWith<$Res> implements $OfferCopyWith<$Res> {
  factory _$OfferCopyWith(_Offer value, $Res Function(_Offer) _then) = __$OfferCopyWithImpl;
@override @useResult
$Res call({
 String id, OfferStatus status, bool iAmDriver, bool proposedByMe, String counterpartName, String? counterpartPhotoId, int pricePerPerson, int partySize, GeoPoint pickup, GeoPoint dropoff, DateTime pickupAt, DateTime expiresAt
});


@override $GeoPointCopyWith<$Res> get pickup;@override $GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class __$OfferCopyWithImpl<$Res>
    implements _$OfferCopyWith<$Res> {
  __$OfferCopyWithImpl(this._self, this._then);

  final _Offer _self;
  final $Res Function(_Offer) _then;

/// Create a copy of Offer
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? status = null,Object? iAmDriver = null,Object? proposedByMe = null,Object? counterpartName = null,Object? counterpartPhotoId = freezed,Object? pricePerPerson = null,Object? partySize = null,Object? pickup = null,Object? dropoff = null,Object? pickupAt = null,Object? expiresAt = null,}) {
  return _then(_Offer(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as OfferStatus,iAmDriver: null == iAmDriver ? _self.iAmDriver : iAmDriver // ignore: cast_nullable_to_non_nullable
as bool,proposedByMe: null == proposedByMe ? _self.proposedByMe : proposedByMe // ignore: cast_nullable_to_non_nullable
as bool,counterpartName: null == counterpartName ? _self.counterpartName : counterpartName // ignore: cast_nullable_to_non_nullable
as String,counterpartPhotoId: freezed == counterpartPhotoId ? _self.counterpartPhotoId : counterpartPhotoId // ignore: cast_nullable_to_non_nullable
as String?,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,pickupAt: null == pickupAt ? _self.pickupAt : pickupAt // ignore: cast_nullable_to_non_nullable
as DateTime,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as DateTime,
  ));
}

/// Create a copy of Offer
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of Offer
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
