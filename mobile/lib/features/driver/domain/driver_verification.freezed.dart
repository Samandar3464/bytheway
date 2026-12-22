// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'driver_verification.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Vehicle {

 String get model; String get plate; String get color; int get seats;
/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$VehicleCopyWith<Vehicle> get copyWith => _$VehicleCopyWithImpl<Vehicle>(this as Vehicle, _$identity);

  /// Serializes this Vehicle to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as Vehicle;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Vehicle&&(identical(other.model, _this.model) || other.model == _this.model)&&(identical(other.plate, _this.plate) || other.plate == _this.plate)&&(identical(other.color, _this.color) || other.color == _this.color)&&(identical(other.seats, _this.seats) || other.seats == _this.seats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as Vehicle;
  return Object.hash(runtimeType,_this.model,_this.plate,_this.color,_this.seats);
}

@override
String toString() {
  final _this = this as Vehicle;
  return 'Vehicle(model: ${_this.model}, plate: ${_this.plate}, color: ${_this.color}, seats: ${_this.seats})';
}


}

/// @nodoc
abstract mixin class $VehicleCopyWith<$Res>  {
  factory $VehicleCopyWith(Vehicle value, $Res Function(Vehicle) _then) = _$VehicleCopyWithImpl;
@useResult
$Res call({
 String model, String plate, String color, int seats
});




}
/// @nodoc
class _$VehicleCopyWithImpl<$Res>
    implements $VehicleCopyWith<$Res> {
  _$VehicleCopyWithImpl(this._self, this._then);

  final Vehicle _self;
  final $Res Function(Vehicle) _then;

/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? model = null,Object? plate = null,Object? color = null,Object? seats = null,}) {
  return _then(Vehicle(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,plate: null == plate ? _self.plate : plate // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [Vehicle].
extension VehiclePatterns on Vehicle {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Vehicle value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Vehicle value)  $default,){
final _that = this;
switch (_that) {
case _Vehicle():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Vehicle value)?  $default,){
final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String model,  String plate,  String color,  int seats)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
return $default(_that.model,_that.plate,_that.color,_that.seats);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String model,  String plate,  String color,  int seats)  $default,) {final _that = this;
switch (_that) {
case _Vehicle():
return $default(_that.model,_that.plate,_that.color,_that.seats);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String model,  String plate,  String color,  int seats)?  $default,) {final _that = this;
switch (_that) {
case _Vehicle() when $default != null:
return $default(_that.model,_that.plate,_that.color,_that.seats);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Vehicle implements Vehicle {
  const _Vehicle({required this.model, required this.plate, required this.color, required this.seats});
  factory _Vehicle.fromJson(Map<String, dynamic> json) => _$VehicleFromJson(json);

@override final  String model;
@override final  String plate;
@override final  String color;
@override final  int seats;

/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$VehicleCopyWith<_Vehicle> get copyWith => __$VehicleCopyWithImpl<_Vehicle>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$VehicleToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _Vehicle&&(identical(other.model, model) || other.model == model)&&(identical(other.plate, plate) || other.plate == plate)&&(identical(other.color, color) || other.color == color)&&(identical(other.seats, seats) || other.seats == seats));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,model,plate,color,seats);
}

@override
String toString() {
    return 'Vehicle(model: $model, plate: $plate, color: $color, seats: $seats)';
}


}

/// @nodoc
abstract mixin class _$VehicleCopyWith<$Res> implements $VehicleCopyWith<$Res> {
  factory _$VehicleCopyWith(_Vehicle value, $Res Function(_Vehicle) _then) = __$VehicleCopyWithImpl;
@override @useResult
$Res call({
 String model, String plate, String color, int seats
});




}
/// @nodoc
class __$VehicleCopyWithImpl<$Res>
    implements _$VehicleCopyWith<$Res> {
  __$VehicleCopyWithImpl(this._self, this._then);

  final _Vehicle _self;
  final $Res Function(_Vehicle) _then;

/// Create a copy of Vehicle
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? model = null,Object? plate = null,Object? color = null,Object? seats = null,}) {
  return _then(_Vehicle(
model: null == model ? _self.model : model // ignore: cast_nullable_to_non_nullable
as String,plate: null == plate ? _self.plate : plate // ignore: cast_nullable_to_non_nullable
as String,color: null == color ? _self.color : color // ignore: cast_nullable_to_non_nullable
as String,seats: null == seats ? _self.seats : seats // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$DriverVerification {

 VerificationStatus get status; Vehicle get vehicle; String? get rejectionReason;
/// Create a copy of DriverVerification
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverVerificationCopyWith<DriverVerification> get copyWith => _$DriverVerificationCopyWithImpl<DriverVerification>(this as DriverVerification, _$identity);

  /// Serializes this DriverVerification to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DriverVerification;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverVerification&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.vehicle, _this.vehicle) || other.vehicle == _this.vehicle)&&(identical(other.rejectionReason, _this.rejectionReason) || other.rejectionReason == _this.rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DriverVerification;
  return Object.hash(runtimeType,_this.status,_this.vehicle,_this.rejectionReason);
}

@override
String toString() {
  final _this = this as DriverVerification;
  return 'DriverVerification(status: ${_this.status}, vehicle: ${_this.vehicle}, rejectionReason: ${_this.rejectionReason})';
}


}

/// @nodoc
abstract mixin class $DriverVerificationCopyWith<$Res>  {
  factory $DriverVerificationCopyWith(DriverVerification value, $Res Function(DriverVerification) _then) = _$DriverVerificationCopyWithImpl;
@useResult
$Res call({
 VerificationStatus status, Vehicle vehicle, String? rejectionReason
});


$VehicleCopyWith<$Res> get vehicle;

}
/// @nodoc
class _$DriverVerificationCopyWithImpl<$Res>
    implements $DriverVerificationCopyWith<$Res> {
  _$DriverVerificationCopyWithImpl(this._self, this._then);

  final DriverVerification _self;
  final $Res Function(DriverVerification) _then;

/// Create a copy of DriverVerification
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? status = null,Object? vehicle = null,Object? rejectionReason = freezed,}) {
  return _then(DriverVerification(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VerificationStatus,vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as Vehicle,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}
/// Create a copy of DriverVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VehicleCopyWith<$Res> get vehicle {
  
  return $VehicleCopyWith<$Res>(_self.vehicle, (value) {
    return _then(_self.copyWith(vehicle: value));
  });
}
}


/// Adds pattern-matching-related methods to [DriverVerification].
extension DriverVerificationPatterns on DriverVerification {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverVerification value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverVerification() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverVerification value)  $default,){
final _that = this;
switch (_that) {
case _DriverVerification():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverVerification value)?  $default,){
final _that = this;
switch (_that) {
case _DriverVerification() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( VerificationStatus status,  Vehicle vehicle,  String? rejectionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverVerification() when $default != null:
return $default(_that.status,_that.vehicle,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( VerificationStatus status,  Vehicle vehicle,  String? rejectionReason)  $default,) {final _that = this;
switch (_that) {
case _DriverVerification():
return $default(_that.status,_that.vehicle,_that.rejectionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( VerificationStatus status,  Vehicle vehicle,  String? rejectionReason)?  $default,) {final _that = this;
switch (_that) {
case _DriverVerification() when $default != null:
return $default(_that.status,_that.vehicle,_that.rejectionReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _DriverVerification implements DriverVerification {
  const _DriverVerification({required this.status, required this.vehicle, this.rejectionReason});
  factory _DriverVerification.fromJson(Map<String, dynamic> json) => _$DriverVerificationFromJson(json);

@override final  VerificationStatus status;
@override final  Vehicle vehicle;
@override final  String? rejectionReason;

/// Create a copy of DriverVerification
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverVerificationCopyWith<_DriverVerification> get copyWith => __$DriverVerificationCopyWithImpl<_DriverVerification>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DriverVerificationToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverVerification&&(identical(other.status, status) || other.status == status)&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.rejectionReason, rejectionReason) || other.rejectionReason == rejectionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,status,vehicle,rejectionReason);
}

@override
String toString() {
    return 'DriverVerification(status: $status, vehicle: $vehicle, rejectionReason: $rejectionReason)';
}


}

/// @nodoc
abstract mixin class _$DriverVerificationCopyWith<$Res> implements $DriverVerificationCopyWith<$Res> {
  factory _$DriverVerificationCopyWith(_DriverVerification value, $Res Function(_DriverVerification) _then) = __$DriverVerificationCopyWithImpl;
@override @useResult
$Res call({
 VerificationStatus status, Vehicle vehicle, String? rejectionReason
});


@override $VehicleCopyWith<$Res> get vehicle;

}
/// @nodoc
class __$DriverVerificationCopyWithImpl<$Res>
    implements _$DriverVerificationCopyWith<$Res> {
  __$DriverVerificationCopyWithImpl(this._self, this._then);

  final _DriverVerification _self;
  final $Res Function(_DriverVerification) _then;

/// Create a copy of DriverVerification
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? status = null,Object? vehicle = null,Object? rejectionReason = freezed,}) {
  return _then(_DriverVerification(
status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as VerificationStatus,vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as Vehicle,rejectionReason: freezed == rejectionReason ? _self.rejectionReason : rejectionReason // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

/// Create a copy of DriverVerification
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VehicleCopyWith<$Res> get vehicle {
  
  return $VehicleCopyWith<$Res>(_self.vehicle, (value) {
    return _then(_self.copyWith(vehicle: value));
  });
}
}

/// @nodoc
mixin _$DriverApplication {

 Vehicle get vehicle; String get driverLicensePath; String get vehicleRegistrationPath;
/// Create a copy of DriverApplication
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DriverApplicationCopyWith<DriverApplication> get copyWith => _$DriverApplicationCopyWithImpl<DriverApplication>(this as DriverApplication, _$identity);



@override
bool operator ==(Object other) {
  final _this = this as DriverApplication;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DriverApplication&&(identical(other.vehicle, _this.vehicle) || other.vehicle == _this.vehicle)&&(identical(other.driverLicensePath, _this.driverLicensePath) || other.driverLicensePath == _this.driverLicensePath)&&(identical(other.vehicleRegistrationPath, _this.vehicleRegistrationPath) || other.vehicleRegistrationPath == _this.vehicleRegistrationPath));
}


@override
int get hashCode {
  final _this = this as DriverApplication;
  return Object.hash(runtimeType,_this.vehicle,_this.driverLicensePath,_this.vehicleRegistrationPath);
}

@override
String toString() {
  final _this = this as DriverApplication;
  return 'DriverApplication(vehicle: ${_this.vehicle}, driverLicensePath: ${_this.driverLicensePath}, vehicleRegistrationPath: ${_this.vehicleRegistrationPath})';
}


}

/// @nodoc
abstract mixin class $DriverApplicationCopyWith<$Res>  {
  factory $DriverApplicationCopyWith(DriverApplication value, $Res Function(DriverApplication) _then) = _$DriverApplicationCopyWithImpl;
@useResult
$Res call({
 Vehicle vehicle, String driverLicensePath, String vehicleRegistrationPath
});


$VehicleCopyWith<$Res> get vehicle;

}
/// @nodoc
class _$DriverApplicationCopyWithImpl<$Res>
    implements $DriverApplicationCopyWith<$Res> {
  _$DriverApplicationCopyWithImpl(this._self, this._then);

  final DriverApplication _self;
  final $Res Function(DriverApplication) _then;

/// Create a copy of DriverApplication
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? vehicle = null,Object? driverLicensePath = null,Object? vehicleRegistrationPath = null,}) {
  return _then(DriverApplication(
vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as Vehicle,driverLicensePath: null == driverLicensePath ? _self.driverLicensePath : driverLicensePath // ignore: cast_nullable_to_non_nullable
as String,vehicleRegistrationPath: null == vehicleRegistrationPath ? _self.vehicleRegistrationPath : vehicleRegistrationPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}
/// Create a copy of DriverApplication
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VehicleCopyWith<$Res> get vehicle {
  
  return $VehicleCopyWith<$Res>(_self.vehicle, (value) {
    return _then(_self.copyWith(vehicle: value));
  });
}
}


/// Adds pattern-matching-related methods to [DriverApplication].
extension DriverApplicationPatterns on DriverApplication {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DriverApplication value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DriverApplication() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DriverApplication value)  $default,){
final _that = this;
switch (_that) {
case _DriverApplication():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DriverApplication value)?  $default,){
final _that = this;
switch (_that) {
case _DriverApplication() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( Vehicle vehicle,  String driverLicensePath,  String vehicleRegistrationPath)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DriverApplication() when $default != null:
return $default(_that.vehicle,_that.driverLicensePath,_that.vehicleRegistrationPath);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( Vehicle vehicle,  String driverLicensePath,  String vehicleRegistrationPath)  $default,) {final _that = this;
switch (_that) {
case _DriverApplication():
return $default(_that.vehicle,_that.driverLicensePath,_that.vehicleRegistrationPath);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( Vehicle vehicle,  String driverLicensePath,  String vehicleRegistrationPath)?  $default,) {final _that = this;
switch (_that) {
case _DriverApplication() when $default != null:
return $default(_that.vehicle,_that.driverLicensePath,_that.vehicleRegistrationPath);case _:
  return null;

}
}

}

/// @nodoc


class _DriverApplication implements DriverApplication {
  const _DriverApplication({required this.vehicle, required this.driverLicensePath, required this.vehicleRegistrationPath});
  

@override final  Vehicle vehicle;
@override final  String driverLicensePath;
@override final  String vehicleRegistrationPath;

/// Create a copy of DriverApplication
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DriverApplicationCopyWith<_DriverApplication> get copyWith => __$DriverApplicationCopyWithImpl<_DriverApplication>(this, _$identity);



@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DriverApplication&&(identical(other.vehicle, vehicle) || other.vehicle == vehicle)&&(identical(other.driverLicensePath, driverLicensePath) || other.driverLicensePath == driverLicensePath)&&(identical(other.vehicleRegistrationPath, vehicleRegistrationPath) || other.vehicleRegistrationPath == vehicleRegistrationPath));
}


@override
int get hashCode {
    return Object.hash(runtimeType,vehicle,driverLicensePath,vehicleRegistrationPath);
}

@override
String toString() {
    return 'DriverApplication(vehicle: $vehicle, driverLicensePath: $driverLicensePath, vehicleRegistrationPath: $vehicleRegistrationPath)';
}


}

/// @nodoc
abstract mixin class _$DriverApplicationCopyWith<$Res> implements $DriverApplicationCopyWith<$Res> {
  factory _$DriverApplicationCopyWith(_DriverApplication value, $Res Function(_DriverApplication) _then) = __$DriverApplicationCopyWithImpl;
@override @useResult
$Res call({
 Vehicle vehicle, String driverLicensePath, String vehicleRegistrationPath
});


@override $VehicleCopyWith<$Res> get vehicle;

}
/// @nodoc
class __$DriverApplicationCopyWithImpl<$Res>
    implements _$DriverApplicationCopyWith<$Res> {
  __$DriverApplicationCopyWithImpl(this._self, this._then);

  final _DriverApplication _self;
  final $Res Function(_DriverApplication) _then;

/// Create a copy of DriverApplication
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? vehicle = null,Object? driverLicensePath = null,Object? vehicleRegistrationPath = null,}) {
  return _then(_DriverApplication(
vehicle: null == vehicle ? _self.vehicle : vehicle // ignore: cast_nullable_to_non_nullable
as Vehicle,driverLicensePath: null == driverLicensePath ? _self.driverLicensePath : driverLicensePath // ignore: cast_nullable_to_non_nullable
as String,vehicleRegistrationPath: null == vehicleRegistrationPath ? _self.vehicleRegistrationPath : vehicleRegistrationPath // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

/// Create a copy of DriverApplication
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$VehicleCopyWith<$Res> get vehicle {
  
  return $VehicleCopyWith<$Res>(_self.vehicle, (value) {
    return _then(_self.copyWith(vehicle: value));
  });
}
}

// dart format on
