// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'radius_limits.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$RadiusLimits {

 double get minKm; double get maxKm; double get defaultKm;
/// Create a copy of RadiusLimits
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$RadiusLimitsCopyWith<RadiusLimits> get copyWith => _$RadiusLimitsCopyWithImpl<RadiusLimits>(this as RadiusLimits, _$identity);

  /// Serializes this RadiusLimits to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as RadiusLimits;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is RadiusLimits&&(identical(other.minKm, _this.minKm) || other.minKm == _this.minKm)&&(identical(other.maxKm, _this.maxKm) || other.maxKm == _this.maxKm)&&(identical(other.defaultKm, _this.defaultKm) || other.defaultKm == _this.defaultKm));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as RadiusLimits;
  return Object.hash(runtimeType,_this.minKm,_this.maxKm,_this.defaultKm);
}

@override
String toString() {
  final _this = this as RadiusLimits;
  return 'RadiusLimits(minKm: ${_this.minKm}, maxKm: ${_this.maxKm}, defaultKm: ${_this.defaultKm})';
}


}

/// @nodoc
abstract mixin class $RadiusLimitsCopyWith<$Res>  {
  factory $RadiusLimitsCopyWith(RadiusLimits value, $Res Function(RadiusLimits) _then) = _$RadiusLimitsCopyWithImpl;
@useResult
$Res call({
 double minKm, double maxKm, double defaultKm
});




}
/// @nodoc
class _$RadiusLimitsCopyWithImpl<$Res>
    implements $RadiusLimitsCopyWith<$Res> {
  _$RadiusLimitsCopyWithImpl(this._self, this._then);

  final RadiusLimits _self;
  final $Res Function(RadiusLimits) _then;

/// Create a copy of RadiusLimits
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? minKm = null,Object? maxKm = null,Object? defaultKm = null,}) {
  return _then(RadiusLimits(
minKm: null == minKm ? _self.minKm : minKm // ignore: cast_nullable_to_non_nullable
as double,maxKm: null == maxKm ? _self.maxKm : maxKm // ignore: cast_nullable_to_non_nullable
as double,defaultKm: null == defaultKm ? _self.defaultKm : defaultKm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}

}


/// Adds pattern-matching-related methods to [RadiusLimits].
extension RadiusLimitsPatterns on RadiusLimits {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _RadiusLimits value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _RadiusLimits() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _RadiusLimits value)  $default,){
final _that = this;
switch (_that) {
case _RadiusLimits():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _RadiusLimits value)?  $default,){
final _that = this;
switch (_that) {
case _RadiusLimits() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( double minKm,  double maxKm,  double defaultKm)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _RadiusLimits() when $default != null:
return $default(_that.minKm,_that.maxKm,_that.defaultKm);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( double minKm,  double maxKm,  double defaultKm)  $default,) {final _that = this;
switch (_that) {
case _RadiusLimits():
return $default(_that.minKm,_that.maxKm,_that.defaultKm);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( double minKm,  double maxKm,  double defaultKm)?  $default,) {final _that = this;
switch (_that) {
case _RadiusLimits() when $default != null:
return $default(_that.minKm,_that.maxKm,_that.defaultKm);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _RadiusLimits extends RadiusLimits {
  const _RadiusLimits({required this.minKm, required this.maxKm, required this.defaultKm}): super._();
  factory _RadiusLimits.fromJson(Map<String, dynamic> json) => _$RadiusLimitsFromJson(json);

@override final  double minKm;
@override final  double maxKm;
@override final  double defaultKm;

/// Create a copy of RadiusLimits
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$RadiusLimitsCopyWith<_RadiusLimits> get copyWith => __$RadiusLimitsCopyWithImpl<_RadiusLimits>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$RadiusLimitsToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _RadiusLimits&&(identical(other.minKm, minKm) || other.minKm == minKm)&&(identical(other.maxKm, maxKm) || other.maxKm == maxKm)&&(identical(other.defaultKm, defaultKm) || other.defaultKm == defaultKm));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,minKm,maxKm,defaultKm);
}

@override
String toString() {
    return 'RadiusLimits(minKm: $minKm, maxKm: $maxKm, defaultKm: $defaultKm)';
}


}

/// @nodoc
abstract mixin class _$RadiusLimitsCopyWith<$Res> implements $RadiusLimitsCopyWith<$Res> {
  factory _$RadiusLimitsCopyWith(_RadiusLimits value, $Res Function(_RadiusLimits) _then) = __$RadiusLimitsCopyWithImpl;
@override @useResult
$Res call({
 double minKm, double maxKm, double defaultKm
});




}
/// @nodoc
class __$RadiusLimitsCopyWithImpl<$Res>
    implements _$RadiusLimitsCopyWith<$Res> {
  __$RadiusLimitsCopyWithImpl(this._self, this._then);

  final _RadiusLimits _self;
  final $Res Function(_RadiusLimits) _then;

/// Create a copy of RadiusLimits
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? minKm = null,Object? maxKm = null,Object? defaultKm = null,}) {
  return _then(_RadiusLimits(
minKm: null == minKm ? _self.minKm : minKm // ignore: cast_nullable_to_non_nullable
as double,maxKm: null == maxKm ? _self.maxKm : maxKm // ignore: cast_nullable_to_non_nullable
as double,defaultKm: null == defaultKm ? _self.defaultKm : defaultKm // ignore: cast_nullable_to_non_nullable
as double,
  ));
}


}

// dart format on
