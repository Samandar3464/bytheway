// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_request.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SavedRequest {

 String get id; String get name; GeoPoint get pickup; GeoPoint get dropoff; int get partySize; int get pricePerPerson;
/// Create a copy of SavedRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedRequestCopyWith<SavedRequest> get copyWith => _$SavedRequestCopyWithImpl<SavedRequest>(this as SavedRequest, _$identity);

  /// Serializes this SavedRequest to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedRequest&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.dropoff, _this.dropoff) || other.dropoff == _this.dropoff)&&(identical(other.partySize, _this.partySize) || other.partySize == _this.partySize)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedRequest;
  return Object.hash(runtimeType,_this.id,_this.name,_this.pickup,_this.dropoff,_this.partySize,_this.pricePerPerson);
}

@override
String toString() {
  final _this = this as SavedRequest;
  return 'SavedRequest(id: ${_this.id}, name: ${_this.name}, pickup: ${_this.pickup}, dropoff: ${_this.dropoff}, partySize: ${_this.partySize}, pricePerPerson: ${_this.pricePerPerson})';
}


}

/// @nodoc
abstract mixin class $SavedRequestCopyWith<$Res>  {
  factory $SavedRequestCopyWith(SavedRequest value, $Res Function(SavedRequest) _then) = _$SavedRequestCopyWithImpl;
@useResult
$Res call({
 String id, String name, GeoPoint pickup, GeoPoint dropoff, int partySize, int pricePerPerson
});


$GeoPointCopyWith<$Res> get pickup;$GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class _$SavedRequestCopyWithImpl<$Res>
    implements $SavedRequestCopyWith<$Res> {
  _$SavedRequestCopyWithImpl(this._self, this._then);

  final SavedRequest _self;
  final $Res Function(SavedRequest) _then;

/// Create a copy of SavedRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? pickup = null,Object? dropoff = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(SavedRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of SavedRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of SavedRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedRequest].
extension SavedRequestPatterns on SavedRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedRequest value)  $default,){
final _that = this;
switch (_that) {
case _SavedRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedRequest value)?  $default,){
final _that = this;
switch (_that) {
case _SavedRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedRequest() when $default != null:
return $default(_that.id,_that.name,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson)  $default,) {final _that = this;
switch (_that) {
case _SavedRequest():
return $default(_that.id,_that.name,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson)?  $default,) {final _that = this;
switch (_that) {
case _SavedRequest() when $default != null:
return $default(_that.id,_that.name,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SavedRequest implements SavedRequest {
  const _SavedRequest({required this.id, required this.name, required this.pickup, required this.dropoff, required this.partySize, required this.pricePerPerson});
  factory _SavedRequest.fromJson(Map<String, dynamic> json) => _$SavedRequestFromJson(json);

@override final  String id;
@override final  String name;
@override final  GeoPoint pickup;
@override final  GeoPoint dropoff;
@override final  int partySize;
@override final  int pricePerPerson;

/// Create a copy of SavedRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedRequestCopyWith<_SavedRequest> get copyWith => __$SavedRequestCopyWithImpl<_SavedRequest>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedRequestToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedRequest&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.dropoff, dropoff) || other.dropoff == dropoff)&&(identical(other.partySize, partySize) || other.partySize == partySize)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,pickup,dropoff,partySize,pricePerPerson);
}

@override
String toString() {
    return 'SavedRequest(id: $id, name: $name, pickup: $pickup, dropoff: $dropoff, partySize: $partySize, pricePerPerson: $pricePerPerson)';
}


}

/// @nodoc
abstract mixin class _$SavedRequestCopyWith<$Res> implements $SavedRequestCopyWith<$Res> {
  factory _$SavedRequestCopyWith(_SavedRequest value, $Res Function(_SavedRequest) _then) = __$SavedRequestCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, GeoPoint pickup, GeoPoint dropoff, int partySize, int pricePerPerson
});


@override $GeoPointCopyWith<$Res> get pickup;@override $GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class __$SavedRequestCopyWithImpl<$Res>
    implements _$SavedRequestCopyWith<$Res> {
  __$SavedRequestCopyWithImpl(this._self, this._then);

  final _SavedRequest _self;
  final $Res Function(_SavedRequest) _then;

/// Create a copy of SavedRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? pickup = null,Object? dropoff = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(_SavedRequest(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of SavedRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of SavedRequest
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
mixin _$NewSavedRequest {

 String get name; GeoPoint get pickup; GeoPoint get dropoff; int get partySize; int get pricePerPerson;
/// Create a copy of NewSavedRequest
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewSavedRequestCopyWith<NewSavedRequest> get copyWith => _$NewSavedRequestCopyWithImpl<NewSavedRequest>(this as NewSavedRequest, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewSavedRequest;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewSavedRequest&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.pickup, _this.pickup) || other.pickup == _this.pickup)&&(identical(other.dropoff, _this.dropoff) || other.dropoff == _this.dropoff)&&(identical(other.partySize, _this.partySize) || other.partySize == _this.partySize)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson));
}


@override
int get hashCode {
  final _this = this as NewSavedRequest;
  return Object.hash(runtimeType,_this.name,_this.pickup,_this.dropoff,_this.partySize,_this.pricePerPerson);
}

@override
String toString() {
  final _this = this as NewSavedRequest;
  return 'NewSavedRequest(name: ${_this.name}, pickup: ${_this.pickup}, dropoff: ${_this.dropoff}, partySize: ${_this.partySize}, pricePerPerson: ${_this.pricePerPerson})';
}


}

/// @nodoc
abstract mixin class $NewSavedRequestCopyWith<$Res>  {
  factory $NewSavedRequestCopyWith(NewSavedRequest value, $Res Function(NewSavedRequest) _then) = _$NewSavedRequestCopyWithImpl;
@useResult
$Res call({
 String name, GeoPoint pickup, GeoPoint dropoff, int partySize, int pricePerPerson
});


$GeoPointCopyWith<$Res> get pickup;$GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class _$NewSavedRequestCopyWithImpl<$Res>
    implements $NewSavedRequestCopyWith<$Res> {
  _$NewSavedRequestCopyWithImpl(this._self, this._then);

  final NewSavedRequest _self;
  final $Res Function(NewSavedRequest) _then;

/// Create a copy of NewSavedRequest
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? pickup = null,Object? dropoff = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(NewSavedRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of NewSavedRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of NewSavedRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get dropoff {
  
  return $GeoPointCopyWith<$Res>(_self.dropoff, (value) {
    return _then(_self.copyWith(dropoff: value));
  });
}
}


/// Adds pattern-matching-related methods to [NewSavedRequest].
extension NewSavedRequestPatterns on NewSavedRequest {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewSavedRequest value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewSavedRequest() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewSavedRequest value)  $default,){
final _that = this;
switch (_that) {
case _NewSavedRequest():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewSavedRequest value)?  $default,){
final _that = this;
switch (_that) {
case _NewSavedRequest() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewSavedRequest() when $default != null:
return $default(_that.name,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson)  $default,) {final _that = this;
switch (_that) {
case _NewSavedRequest():
return $default(_that.name,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  GeoPoint pickup,  GeoPoint dropoff,  int partySize,  int pricePerPerson)?  $default,) {final _that = this;
switch (_that) {
case _NewSavedRequest() when $default != null:
return $default(_that.name,_that.pickup,_that.dropoff,_that.partySize,_that.pricePerPerson);case _:
  return null;

}
}

}

/// @nodoc


class _NewSavedRequest implements NewSavedRequest {
  const _NewSavedRequest({required this.name, required this.pickup, required this.dropoff, required this.partySize, required this.pricePerPerson});
  

@override final  String name;
@override final  GeoPoint pickup;
@override final  GeoPoint dropoff;
@override final  int partySize;
@override final  int pricePerPerson;

/// Create a copy of NewSavedRequest
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewSavedRequestCopyWith<_NewSavedRequest> get copyWith => __$NewSavedRequestCopyWithImpl<_NewSavedRequest>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewSavedRequest&&(identical(other.name, name) || other.name == name)&&(identical(other.pickup, pickup) || other.pickup == pickup)&&(identical(other.dropoff, dropoff) || other.dropoff == dropoff)&&(identical(other.partySize, partySize) || other.partySize == partySize)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,pickup,dropoff,partySize,pricePerPerson);
}

@override
String toString() {
    return 'NewSavedRequest(name: $name, pickup: $pickup, dropoff: $dropoff, partySize: $partySize, pricePerPerson: $pricePerPerson)';
}


}

/// @nodoc
abstract mixin class _$NewSavedRequestCopyWith<$Res> implements $NewSavedRequestCopyWith<$Res> {
  factory _$NewSavedRequestCopyWith(_NewSavedRequest value, $Res Function(_NewSavedRequest) _then) = __$NewSavedRequestCopyWithImpl;
@override @useResult
$Res call({
 String name, GeoPoint pickup, GeoPoint dropoff, int partySize, int pricePerPerson
});


@override $GeoPointCopyWith<$Res> get pickup;@override $GeoPointCopyWith<$Res> get dropoff;

}
/// @nodoc
class __$NewSavedRequestCopyWithImpl<$Res>
    implements _$NewSavedRequestCopyWith<$Res> {
  __$NewSavedRequestCopyWithImpl(this._self, this._then);

  final _NewSavedRequest _self;
  final $Res Function(_NewSavedRequest) _then;

/// Create a copy of NewSavedRequest
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? pickup = null,Object? dropoff = null,Object? partySize = null,Object? pricePerPerson = null,}) {
  return _then(_NewSavedRequest(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,pickup: null == pickup ? _self.pickup : pickup // ignore: cast_nullable_to_non_nullable
as GeoPoint,dropoff: null == dropoff ? _self.dropoff : dropoff // ignore: cast_nullable_to_non_nullable
as GeoPoint,partySize: null == partySize ? _self.partySize : partySize // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of NewSavedRequest
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get pickup {
  
  return $GeoPointCopyWith<$Res>(_self.pickup, (value) {
    return _then(_self.copyWith(pickup: value));
  });
}/// Create a copy of NewSavedRequest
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
