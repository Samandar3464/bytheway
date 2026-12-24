// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'saved_route.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$SavedRoute {

 String get id; String get name; GeoPoint get start; GeoPoint get end; double get radiusKm; int get seats; int get pricePerPerson;
/// Create a copy of SavedRoute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SavedRouteCopyWith<SavedRoute> get copyWith => _$SavedRouteCopyWithImpl<SavedRoute>(this as SavedRoute, _$identity);

  /// Serializes this SavedRoute to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as SavedRoute;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SavedRoute&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.radiusKm, _this.radiusKm) || other.radiusKm == _this.radiusKm)&&(identical(other.seats, _this.seats) || other.seats == _this.seats)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as SavedRoute;
  return Object.hash(runtimeType,_this.id,_this.name,_this.start,_this.end,_this.radiusKm,_this.seats,_this.pricePerPerson);
}

@override
String toString() {
  final _this = this as SavedRoute;
  return 'SavedRoute(id: ${_this.id}, name: ${_this.name}, start: ${_this.start}, end: ${_this.end}, radiusKm: ${_this.radiusKm}, seats: ${_this.seats}, pricePerPerson: ${_this.pricePerPerson})';
}


}

/// @nodoc
abstract mixin class $SavedRouteCopyWith<$Res>  {
  factory $SavedRouteCopyWith(SavedRoute value, $Res Function(SavedRoute) _then) = _$SavedRouteCopyWithImpl;
@useResult
$Res call({
 String id, String name, GeoPoint start, GeoPoint end, double radiusKm, int seats, int pricePerPerson
});


$GeoPointCopyWith<$Res> get start;$GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class _$SavedRouteCopyWithImpl<$Res>
    implements $SavedRouteCopyWith<$Res> {
  _$SavedRouteCopyWithImpl(this._self, this._then);

  final SavedRoute _self;
  final $Res Function(SavedRoute) _then;

/// Create a copy of SavedRoute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? start = null,Object? end = null,Object? radiusKm = null,Object? seats = null,Object? pricePerPerson = null,}) {
  return _then(SavedRoute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of SavedRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of SavedRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get end {
  
  return $GeoPointCopyWith<$Res>(_self.end, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}


/// Adds pattern-matching-related methods to [SavedRoute].
extension SavedRoutePatterns on SavedRoute {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SavedRoute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SavedRoute() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SavedRoute value)  $default,){
final _that = this;
switch (_that) {
case _SavedRoute():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SavedRoute value)?  $default,){
final _that = this;
switch (_that) {
case _SavedRoute() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  GeoPoint start,  GeoPoint end,  double radiusKm,  int seats,  int pricePerPerson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SavedRoute() when $default != null:
return $default(_that.id,_that.name,_that.start,_that.end,_that.radiusKm,_that.seats,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  GeoPoint start,  GeoPoint end,  double radiusKm,  int seats,  int pricePerPerson)  $default,) {final _that = this;
switch (_that) {
case _SavedRoute():
return $default(_that.id,_that.name,_that.start,_that.end,_that.radiusKm,_that.seats,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  GeoPoint start,  GeoPoint end,  double radiusKm,  int seats,  int pricePerPerson)?  $default,) {final _that = this;
switch (_that) {
case _SavedRoute() when $default != null:
return $default(_that.id,_that.name,_that.start,_that.end,_that.radiusKm,_that.seats,_that.pricePerPerson);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SavedRoute implements SavedRoute {
  const _SavedRoute({required this.id, required this.name, required this.start, required this.end, required this.radiusKm, required this.seats, required this.pricePerPerson});
  factory _SavedRoute.fromJson(Map<String, dynamic> json) => _$SavedRouteFromJson(json);

@override final  String id;
@override final  String name;
@override final  GeoPoint start;
@override final  GeoPoint end;
@override final  double radiusKm;
@override final  int seats;
@override final  int pricePerPerson;

/// Create a copy of SavedRoute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SavedRouteCopyWith<_SavedRoute> get copyWith => __$SavedRouteCopyWithImpl<_SavedRoute>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SavedRouteToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _SavedRoute&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.seats, seats) || other.seats == seats)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,start,end,radiusKm,seats,pricePerPerson);
}

@override
String toString() {
    return 'SavedRoute(id: $id, name: $name, start: $start, end: $end, radiusKm: $radiusKm, seats: $seats, pricePerPerson: $pricePerPerson)';
}


}

/// @nodoc
abstract mixin class _$SavedRouteCopyWith<$Res> implements $SavedRouteCopyWith<$Res> {
  factory _$SavedRouteCopyWith(_SavedRoute value, $Res Function(_SavedRoute) _then) = __$SavedRouteCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, GeoPoint start, GeoPoint end, double radiusKm, int seats, int pricePerPerson
});


@override $GeoPointCopyWith<$Res> get start;@override $GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class __$SavedRouteCopyWithImpl<$Res>
    implements _$SavedRouteCopyWith<$Res> {
  __$SavedRouteCopyWithImpl(this._self, this._then);

  final _SavedRoute _self;
  final $Res Function(_SavedRoute) _then;

/// Create a copy of SavedRoute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? start = null,Object? end = null,Object? radiusKm = null,Object? seats = null,Object? pricePerPerson = null,}) {
  return _then(_SavedRoute(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of SavedRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of SavedRoute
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
mixin _$NewSavedRoute {

 String get name; GeoPoint get start; GeoPoint get end; double get radiusKm; int get seats; int get pricePerPerson;
/// Create a copy of NewSavedRoute
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$NewSavedRouteCopyWith<NewSavedRoute> get copyWith => _$NewSavedRouteCopyWithImpl<NewSavedRoute>(this as NewSavedRoute, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as NewSavedRoute;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is NewSavedRoute&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.start, _this.start) || other.start == _this.start)&&(identical(other.end, _this.end) || other.end == _this.end)&&(identical(other.radiusKm, _this.radiusKm) || other.radiusKm == _this.radiusKm)&&(identical(other.seats, _this.seats) || other.seats == _this.seats)&&(identical(other.pricePerPerson, _this.pricePerPerson) || other.pricePerPerson == _this.pricePerPerson));
}


@override
int get hashCode {
  final _this = this as NewSavedRoute;
  return Object.hash(runtimeType,_this.name,_this.start,_this.end,_this.radiusKm,_this.seats,_this.pricePerPerson);
}

@override
String toString() {
  final _this = this as NewSavedRoute;
  return 'NewSavedRoute(name: ${_this.name}, start: ${_this.start}, end: ${_this.end}, radiusKm: ${_this.radiusKm}, seats: ${_this.seats}, pricePerPerson: ${_this.pricePerPerson})';
}


}

/// @nodoc
abstract mixin class $NewSavedRouteCopyWith<$Res>  {
  factory $NewSavedRouteCopyWith(NewSavedRoute value, $Res Function(NewSavedRoute) _then) = _$NewSavedRouteCopyWithImpl;
@useResult
$Res call({
 String name, GeoPoint start, GeoPoint end, double radiusKm, int seats, int pricePerPerson
});


$GeoPointCopyWith<$Res> get start;$GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class _$NewSavedRouteCopyWithImpl<$Res>
    implements $NewSavedRouteCopyWith<$Res> {
  _$NewSavedRouteCopyWithImpl(this._self, this._then);

  final NewSavedRoute _self;
  final $Res Function(NewSavedRoute) _then;

/// Create a copy of NewSavedRoute
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? start = null,Object? end = null,Object? radiusKm = null,Object? seats = null,Object? pricePerPerson = null,}) {
  return _then(NewSavedRoute(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}
/// Create a copy of NewSavedRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of NewSavedRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get end {
  
  return $GeoPointCopyWith<$Res>(_self.end, (value) {
    return _then(_self.copyWith(end: value));
  });
}
}


/// Adds pattern-matching-related methods to [NewSavedRoute].
extension NewSavedRoutePatterns on NewSavedRoute {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _NewSavedRoute value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _NewSavedRoute() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _NewSavedRoute value)  $default,){
final _that = this;
switch (_that) {
case _NewSavedRoute():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _NewSavedRoute value)?  $default,){
final _that = this;
switch (_that) {
case _NewSavedRoute() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  GeoPoint start,  GeoPoint end,  double radiusKm,  int seats,  int pricePerPerson)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _NewSavedRoute() when $default != null:
return $default(_that.name,_that.start,_that.end,_that.radiusKm,_that.seats,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  GeoPoint start,  GeoPoint end,  double radiusKm,  int seats,  int pricePerPerson)  $default,) {final _that = this;
switch (_that) {
case _NewSavedRoute():
return $default(_that.name,_that.start,_that.end,_that.radiusKm,_that.seats,_that.pricePerPerson);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  GeoPoint start,  GeoPoint end,  double radiusKm,  int seats,  int pricePerPerson)?  $default,) {final _that = this;
switch (_that) {
case _NewSavedRoute() when $default != null:
return $default(_that.name,_that.start,_that.end,_that.radiusKm,_that.seats,_that.pricePerPerson);case _:
  return null;

}
}

}

/// @nodoc


class _NewSavedRoute implements NewSavedRoute {
  const _NewSavedRoute({required this.name, required this.start, required this.end, required this.radiusKm, required this.seats, required this.pricePerPerson});
  

@override final  String name;
@override final  GeoPoint start;
@override final  GeoPoint end;
@override final  double radiusKm;
@override final  int seats;
@override final  int pricePerPerson;

/// Create a copy of NewSavedRoute
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$NewSavedRouteCopyWith<_NewSavedRoute> get copyWith => __$NewSavedRouteCopyWithImpl<_NewSavedRoute>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _NewSavedRoute&&(identical(other.name, name) || other.name == name)&&(identical(other.start, start) || other.start == start)&&(identical(other.end, end) || other.end == end)&&(identical(other.radiusKm, radiusKm) || other.radiusKm == radiusKm)&&(identical(other.seats, seats) || other.seats == seats)&&(identical(other.pricePerPerson, pricePerPerson) || other.pricePerPerson == pricePerPerson));
}


@override
int get hashCode {
    return Object.hash(runtimeType,name,start,end,radiusKm,seats,pricePerPerson);
}

@override
String toString() {
    return 'NewSavedRoute(name: $name, start: $start, end: $end, radiusKm: $radiusKm, seats: $seats, pricePerPerson: $pricePerPerson)';
}


}

/// @nodoc
abstract mixin class _$NewSavedRouteCopyWith<$Res> implements $NewSavedRouteCopyWith<$Res> {
  factory _$NewSavedRouteCopyWith(_NewSavedRoute value, $Res Function(_NewSavedRoute) _then) = __$NewSavedRouteCopyWithImpl;
@override @useResult
$Res call({
 String name, GeoPoint start, GeoPoint end, double radiusKm, int seats, int pricePerPerson
});


@override $GeoPointCopyWith<$Res> get start;@override $GeoPointCopyWith<$Res> get end;

}
/// @nodoc
class __$NewSavedRouteCopyWithImpl<$Res>
    implements _$NewSavedRouteCopyWith<$Res> {
  __$NewSavedRouteCopyWithImpl(this._self, this._then);

  final _NewSavedRoute _self;
  final $Res Function(_NewSavedRoute) _then;

/// Create a copy of NewSavedRoute
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? start = null,Object? end = null,Object? radiusKm = null,Object? seats = null,Object? pricePerPerson = null,}) {
  return _then(_NewSavedRoute(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,start: null == start ? _self.start : start // ignore: cast_nullable_to_non_nullable
as GeoPoint,end: null == end ? _self.end : end // ignore: cast_nullable_to_non_nullable
as GeoPoint,radiusKm: null == radiusKm ? _self.radiusKm : radiusKm // ignore: cast_nullable_to_non_nullable
as double,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,pricePerPerson: null == pricePerPerson ? _self.pricePerPerson : pricePerPerson // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

/// Create a copy of NewSavedRoute
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$GeoPointCopyWith<$Res> get start {
  
  return $GeoPointCopyWith<$Res>(_self.start, (value) {
    return _then(_self.copyWith(start: value));
  });
}/// Create a copy of NewSavedRoute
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
