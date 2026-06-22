// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'gift.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Gift {

 String get id; String get coupleId; String get creatorId; String get name; String? get description; String get image; int get pointsCost; int get quantity; int get remainingQuantity; String? get pricedBy; String? get pricedAt; bool get isActive; String get createdAt; String get updatedAt;
/// Create a copy of Gift
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GiftCopyWith<Gift> get copyWith => _$GiftCopyWithImpl<Gift>(this as Gift, _$identity);

  /// Serializes this Gift to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Gift&&(identical(other.id, id) || other.id == id)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.pointsCost, pointsCost) || other.pointsCost == pointsCost)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.remainingQuantity, remainingQuantity) || other.remainingQuantity == remainingQuantity)&&(identical(other.pricedBy, pricedBy) || other.pricedBy == pricedBy)&&(identical(other.pricedAt, pricedAt) || other.pricedAt == pricedAt)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coupleId,creatorId,name,description,image,pointsCost,quantity,remainingQuantity,pricedBy,pricedAt,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'Gift(id: $id, coupleId: $coupleId, creatorId: $creatorId, name: $name, description: $description, image: $image, pointsCost: $pointsCost, quantity: $quantity, remainingQuantity: $remainingQuantity, pricedBy: $pricedBy, pricedAt: $pricedAt, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $GiftCopyWith<$Res>  {
  factory $GiftCopyWith(Gift value, $Res Function(Gift) _then) = _$GiftCopyWithImpl;
@useResult
$Res call({
 String id, String coupleId, String creatorId, String name, String? description, String image, int pointsCost, int quantity, int remainingQuantity, String? pricedBy, String? pricedAt, bool isActive, String createdAt, String updatedAt
});




}
/// @nodoc
class _$GiftCopyWithImpl<$Res>
    implements $GiftCopyWith<$Res> {
  _$GiftCopyWithImpl(this._self, this._then);

  final Gift _self;
  final $Res Function(Gift) _then;

/// Create a copy of Gift
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? coupleId = null,Object? creatorId = null,Object? name = null,Object? description = freezed,Object? image = null,Object? pointsCost = null,Object? quantity = null,Object? remainingQuantity = null,Object? pricedBy = freezed,Object? pricedAt = freezed,Object? isActive = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,pointsCost: null == pointsCost ? _self.pointsCost : pointsCost // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,remainingQuantity: null == remainingQuantity ? _self.remainingQuantity : remainingQuantity // ignore: cast_nullable_to_non_nullable
as int,pricedBy: freezed == pricedBy ? _self.pricedBy : pricedBy // ignore: cast_nullable_to_non_nullable
as String?,pricedAt: freezed == pricedAt ? _self.pricedAt : pricedAt // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Gift].
extension GiftPatterns on Gift {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Gift value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Gift() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Gift value)  $default,){
final _that = this;
switch (_that) {
case _Gift():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Gift value)?  $default,){
final _that = this;
switch (_that) {
case _Gift() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String coupleId,  String creatorId,  String name,  String? description,  String image,  int pointsCost,  int quantity,  int remainingQuantity,  String? pricedBy,  String? pricedAt,  bool isActive,  String createdAt,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Gift() when $default != null:
return $default(_that.id,_that.coupleId,_that.creatorId,_that.name,_that.description,_that.image,_that.pointsCost,_that.quantity,_that.remainingQuantity,_that.pricedBy,_that.pricedAt,_that.isActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String coupleId,  String creatorId,  String name,  String? description,  String image,  int pointsCost,  int quantity,  int remainingQuantity,  String? pricedBy,  String? pricedAt,  bool isActive,  String createdAt,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Gift():
return $default(_that.id,_that.coupleId,_that.creatorId,_that.name,_that.description,_that.image,_that.pointsCost,_that.quantity,_that.remainingQuantity,_that.pricedBy,_that.pricedAt,_that.isActive,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String coupleId,  String creatorId,  String name,  String? description,  String image,  int pointsCost,  int quantity,  int remainingQuantity,  String? pricedBy,  String? pricedAt,  bool isActive,  String createdAt,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Gift() when $default != null:
return $default(_that.id,_that.coupleId,_that.creatorId,_that.name,_that.description,_that.image,_that.pointsCost,_that.quantity,_that.remainingQuantity,_that.pricedBy,_that.pricedAt,_that.isActive,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Gift implements Gift {
  const _Gift({required this.id, required this.coupleId, required this.creatorId, required this.name, this.description, this.image = '', this.pointsCost = 0, this.quantity = 1, this.remainingQuantity = 1, this.pricedBy, this.pricedAt, this.isActive = true, required this.createdAt, required this.updatedAt});
  factory _Gift.fromJson(Map<String, dynamic> json) => _$GiftFromJson(json);

@override final  String id;
@override final  String coupleId;
@override final  String creatorId;
@override final  String name;
@override final  String? description;
@override@JsonKey() final  String image;
@override@JsonKey() final  int pointsCost;
@override@JsonKey() final  int quantity;
@override@JsonKey() final  int remainingQuantity;
@override final  String? pricedBy;
@override final  String? pricedAt;
@override@JsonKey() final  bool isActive;
@override final  String createdAt;
@override final  String updatedAt;

/// Create a copy of Gift
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GiftCopyWith<_Gift> get copyWith => __$GiftCopyWithImpl<_Gift>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GiftToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Gift&&(identical(other.id, id) || other.id == id)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.pointsCost, pointsCost) || other.pointsCost == pointsCost)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.remainingQuantity, remainingQuantity) || other.remainingQuantity == remainingQuantity)&&(identical(other.pricedBy, pricedBy) || other.pricedBy == pricedBy)&&(identical(other.pricedAt, pricedAt) || other.pricedAt == pricedAt)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coupleId,creatorId,name,description,image,pointsCost,quantity,remainingQuantity,pricedBy,pricedAt,isActive,createdAt,updatedAt);

@override
String toString() {
  return 'Gift(id: $id, coupleId: $coupleId, creatorId: $creatorId, name: $name, description: $description, image: $image, pointsCost: $pointsCost, quantity: $quantity, remainingQuantity: $remainingQuantity, pricedBy: $pricedBy, pricedAt: $pricedAt, isActive: $isActive, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$GiftCopyWith<$Res> implements $GiftCopyWith<$Res> {
  factory _$GiftCopyWith(_Gift value, $Res Function(_Gift) _then) = __$GiftCopyWithImpl;
@override @useResult
$Res call({
 String id, String coupleId, String creatorId, String name, String? description, String image, int pointsCost, int quantity, int remainingQuantity, String? pricedBy, String? pricedAt, bool isActive, String createdAt, String updatedAt
});




}
/// @nodoc
class __$GiftCopyWithImpl<$Res>
    implements _$GiftCopyWith<$Res> {
  __$GiftCopyWithImpl(this._self, this._then);

  final _Gift _self;
  final $Res Function(_Gift) _then;

/// Create a copy of Gift
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? coupleId = null,Object? creatorId = null,Object? name = null,Object? description = freezed,Object? image = null,Object? pointsCost = null,Object? quantity = null,Object? remainingQuantity = null,Object? pricedBy = freezed,Object? pricedAt = freezed,Object? isActive = null,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Gift(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: null == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String,pointsCost: null == pointsCost ? _self.pointsCost : pointsCost // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,remainingQuantity: null == remainingQuantity ? _self.remainingQuantity : remainingQuantity // ignore: cast_nullable_to_non_nullable
as int,pricedBy: freezed == pricedBy ? _self.pricedBy : pricedBy // ignore: cast_nullable_to_non_nullable
as String?,pricedAt: freezed == pricedAt ? _self.pricedAt : pricedAt // ignore: cast_nullable_to_non_nullable
as String?,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CreateGiftParams {

 String get name; String? get description; String? get image; int get quantity;
/// Create a copy of CreateGiftParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateGiftParamsCopyWith<CreateGiftParams> get copyWith => _$CreateGiftParamsCopyWithImpl<CreateGiftParams>(this as CreateGiftParams, _$identity);

  /// Serializes this CreateGiftParams to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateGiftParams&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,description,image,quantity);

@override
String toString() {
  return 'CreateGiftParams(name: $name, description: $description, image: $image, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class $CreateGiftParamsCopyWith<$Res>  {
  factory $CreateGiftParamsCopyWith(CreateGiftParams value, $Res Function(CreateGiftParams) _then) = _$CreateGiftParamsCopyWithImpl;
@useResult
$Res call({
 String name, String? description, String? image, int quantity
});




}
/// @nodoc
class _$CreateGiftParamsCopyWithImpl<$Res>
    implements $CreateGiftParamsCopyWith<$Res> {
  _$CreateGiftParamsCopyWithImpl(this._self, this._then);

  final CreateGiftParams _self;
  final $Res Function(CreateGiftParams) _then;

/// Create a copy of CreateGiftParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? name = null,Object? description = freezed,Object? image = freezed,Object? quantity = null,}) {
  return _then(_self.copyWith(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateGiftParams].
extension CreateGiftParamsPatterns on CreateGiftParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateGiftParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateGiftParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateGiftParams value)  $default,){
final _that = this;
switch (_that) {
case _CreateGiftParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateGiftParams value)?  $default,){
final _that = this;
switch (_that) {
case _CreateGiftParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String name,  String? description,  String? image,  int quantity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateGiftParams() when $default != null:
return $default(_that.name,_that.description,_that.image,_that.quantity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String name,  String? description,  String? image,  int quantity)  $default,) {final _that = this;
switch (_that) {
case _CreateGiftParams():
return $default(_that.name,_that.description,_that.image,_that.quantity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String name,  String? description,  String? image,  int quantity)?  $default,) {final _that = this;
switch (_that) {
case _CreateGiftParams() when $default != null:
return $default(_that.name,_that.description,_that.image,_that.quantity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateGiftParams implements CreateGiftParams {
  const _CreateGiftParams({required this.name, this.description, this.image, this.quantity = 1});
  factory _CreateGiftParams.fromJson(Map<String, dynamic> json) => _$CreateGiftParamsFromJson(json);

@override final  String name;
@override final  String? description;
@override final  String? image;
@override@JsonKey() final  int quantity;

/// Create a copy of CreateGiftParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateGiftParamsCopyWith<_CreateGiftParams> get copyWith => __$CreateGiftParamsCopyWithImpl<_CreateGiftParams>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateGiftParamsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateGiftParams&&(identical(other.name, name) || other.name == name)&&(identical(other.description, description) || other.description == description)&&(identical(other.image, image) || other.image == image)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,name,description,image,quantity);

@override
String toString() {
  return 'CreateGiftParams(name: $name, description: $description, image: $image, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class _$CreateGiftParamsCopyWith<$Res> implements $CreateGiftParamsCopyWith<$Res> {
  factory _$CreateGiftParamsCopyWith(_CreateGiftParams value, $Res Function(_CreateGiftParams) _then) = __$CreateGiftParamsCopyWithImpl;
@override @useResult
$Res call({
 String name, String? description, String? image, int quantity
});




}
/// @nodoc
class __$CreateGiftParamsCopyWithImpl<$Res>
    implements _$CreateGiftParamsCopyWith<$Res> {
  __$CreateGiftParamsCopyWithImpl(this._self, this._then);

  final _CreateGiftParams _self;
  final $Res Function(_CreateGiftParams) _then;

/// Create a copy of CreateGiftParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? name = null,Object? description = freezed,Object? image = freezed,Object? quantity = null,}) {
  return _then(_CreateGiftParams(
name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,image: freezed == image ? _self.image : image // ignore: cast_nullable_to_non_nullable
as String?,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$SetGiftPriceParams {

 int get pointsCost;
/// Create a copy of SetGiftPriceParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$SetGiftPriceParamsCopyWith<SetGiftPriceParams> get copyWith => _$SetGiftPriceParamsCopyWithImpl<SetGiftPriceParams>(this as SetGiftPriceParams, _$identity);

  /// Serializes this SetGiftPriceParams to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is SetGiftPriceParams&&(identical(other.pointsCost, pointsCost) || other.pointsCost == pointsCost));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pointsCost);

@override
String toString() {
  return 'SetGiftPriceParams(pointsCost: $pointsCost)';
}


}

/// @nodoc
abstract mixin class $SetGiftPriceParamsCopyWith<$Res>  {
  factory $SetGiftPriceParamsCopyWith(SetGiftPriceParams value, $Res Function(SetGiftPriceParams) _then) = _$SetGiftPriceParamsCopyWithImpl;
@useResult
$Res call({
 int pointsCost
});




}
/// @nodoc
class _$SetGiftPriceParamsCopyWithImpl<$Res>
    implements $SetGiftPriceParamsCopyWith<$Res> {
  _$SetGiftPriceParamsCopyWithImpl(this._self, this._then);

  final SetGiftPriceParams _self;
  final $Res Function(SetGiftPriceParams) _then;

/// Create a copy of SetGiftPriceParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? pointsCost = null,}) {
  return _then(_self.copyWith(
pointsCost: null == pointsCost ? _self.pointsCost : pointsCost // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [SetGiftPriceParams].
extension SetGiftPriceParamsPatterns on SetGiftPriceParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _SetGiftPriceParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _SetGiftPriceParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _SetGiftPriceParams value)  $default,){
final _that = this;
switch (_that) {
case _SetGiftPriceParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _SetGiftPriceParams value)?  $default,){
final _that = this;
switch (_that) {
case _SetGiftPriceParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int pointsCost)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _SetGiftPriceParams() when $default != null:
return $default(_that.pointsCost);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int pointsCost)  $default,) {final _that = this;
switch (_that) {
case _SetGiftPriceParams():
return $default(_that.pointsCost);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int pointsCost)?  $default,) {final _that = this;
switch (_that) {
case _SetGiftPriceParams() when $default != null:
return $default(_that.pointsCost);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _SetGiftPriceParams implements SetGiftPriceParams {
  const _SetGiftPriceParams({required this.pointsCost});
  factory _SetGiftPriceParams.fromJson(Map<String, dynamic> json) => _$SetGiftPriceParamsFromJson(json);

@override final  int pointsCost;

/// Create a copy of SetGiftPriceParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$SetGiftPriceParamsCopyWith<_SetGiftPriceParams> get copyWith => __$SetGiftPriceParamsCopyWithImpl<_SetGiftPriceParams>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$SetGiftPriceParamsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _SetGiftPriceParams&&(identical(other.pointsCost, pointsCost) || other.pointsCost == pointsCost));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,pointsCost);

@override
String toString() {
  return 'SetGiftPriceParams(pointsCost: $pointsCost)';
}


}

/// @nodoc
abstract mixin class _$SetGiftPriceParamsCopyWith<$Res> implements $SetGiftPriceParamsCopyWith<$Res> {
  factory _$SetGiftPriceParamsCopyWith(_SetGiftPriceParams value, $Res Function(_SetGiftPriceParams) _then) = __$SetGiftPriceParamsCopyWithImpl;
@override @useResult
$Res call({
 int pointsCost
});




}
/// @nodoc
class __$SetGiftPriceParamsCopyWithImpl<$Res>
    implements _$SetGiftPriceParamsCopyWith<$Res> {
  __$SetGiftPriceParamsCopyWithImpl(this._self, this._then);

  final _SetGiftPriceParams _self;
  final $Res Function(_SetGiftPriceParams) _then;

/// Create a copy of SetGiftPriceParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? pointsCost = null,}) {
  return _then(_SetGiftPriceParams(
pointsCost: null == pointsCost ? _self.pointsCost : pointsCost // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$GiftExchange {

 String get id; String get coupleId; String get userId; String get giftId; String get giftName; int get pointsCost; int get quantity; ExchangeStatus get status; String? get cancelReason; String? get confirmedAt; String? get receivedAt; String get createdAt; String get updatedAt;
/// Create a copy of GiftExchange
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$GiftExchangeCopyWith<GiftExchange> get copyWith => _$GiftExchangeCopyWithImpl<GiftExchange>(this as GiftExchange, _$identity);

  /// Serializes this GiftExchange to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is GiftExchange&&(identical(other.id, id) || other.id == id)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.giftId, giftId) || other.giftId == giftId)&&(identical(other.giftName, giftName) || other.giftName == giftName)&&(identical(other.pointsCost, pointsCost) || other.pointsCost == pointsCost)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coupleId,userId,giftId,giftName,pointsCost,quantity,status,cancelReason,confirmedAt,receivedAt,createdAt,updatedAt);

@override
String toString() {
  return 'GiftExchange(id: $id, coupleId: $coupleId, userId: $userId, giftId: $giftId, giftName: $giftName, pointsCost: $pointsCost, quantity: $quantity, status: $status, cancelReason: $cancelReason, confirmedAt: $confirmedAt, receivedAt: $receivedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $GiftExchangeCopyWith<$Res>  {
  factory $GiftExchangeCopyWith(GiftExchange value, $Res Function(GiftExchange) _then) = _$GiftExchangeCopyWithImpl;
@useResult
$Res call({
 String id, String coupleId, String userId, String giftId, String giftName, int pointsCost, int quantity, ExchangeStatus status, String? cancelReason, String? confirmedAt, String? receivedAt, String createdAt, String updatedAt
});




}
/// @nodoc
class _$GiftExchangeCopyWithImpl<$Res>
    implements $GiftExchangeCopyWith<$Res> {
  _$GiftExchangeCopyWithImpl(this._self, this._then);

  final GiftExchange _self;
  final $Res Function(GiftExchange) _then;

/// Create a copy of GiftExchange
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? coupleId = null,Object? userId = null,Object? giftId = null,Object? giftName = null,Object? pointsCost = null,Object? quantity = null,Object? status = null,Object? cancelReason = freezed,Object? confirmedAt = freezed,Object? receivedAt = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,giftId: null == giftId ? _self.giftId : giftId // ignore: cast_nullable_to_non_nullable
as String,giftName: null == giftName ? _self.giftName : giftName // ignore: cast_nullable_to_non_nullable
as String,pointsCost: null == pointsCost ? _self.pointsCost : pointsCost // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExchangeStatus,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as String?,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [GiftExchange].
extension GiftExchangePatterns on GiftExchange {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _GiftExchange value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _GiftExchange() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _GiftExchange value)  $default,){
final _that = this;
switch (_that) {
case _GiftExchange():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _GiftExchange value)?  $default,){
final _that = this;
switch (_that) {
case _GiftExchange() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String coupleId,  String userId,  String giftId,  String giftName,  int pointsCost,  int quantity,  ExchangeStatus status,  String? cancelReason,  String? confirmedAt,  String? receivedAt,  String createdAt,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _GiftExchange() when $default != null:
return $default(_that.id,_that.coupleId,_that.userId,_that.giftId,_that.giftName,_that.pointsCost,_that.quantity,_that.status,_that.cancelReason,_that.confirmedAt,_that.receivedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String coupleId,  String userId,  String giftId,  String giftName,  int pointsCost,  int quantity,  ExchangeStatus status,  String? cancelReason,  String? confirmedAt,  String? receivedAt,  String createdAt,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _GiftExchange():
return $default(_that.id,_that.coupleId,_that.userId,_that.giftId,_that.giftName,_that.pointsCost,_that.quantity,_that.status,_that.cancelReason,_that.confirmedAt,_that.receivedAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String coupleId,  String userId,  String giftId,  String giftName,  int pointsCost,  int quantity,  ExchangeStatus status,  String? cancelReason,  String? confirmedAt,  String? receivedAt,  String createdAt,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _GiftExchange() when $default != null:
return $default(_that.id,_that.coupleId,_that.userId,_that.giftId,_that.giftName,_that.pointsCost,_that.quantity,_that.status,_that.cancelReason,_that.confirmedAt,_that.receivedAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _GiftExchange implements GiftExchange {
  const _GiftExchange({required this.id, required this.coupleId, required this.userId, required this.giftId, required this.giftName, this.pointsCost = 0, this.quantity = 1, this.status = ExchangeStatus.pending, this.cancelReason, this.confirmedAt, this.receivedAt, required this.createdAt, required this.updatedAt});
  factory _GiftExchange.fromJson(Map<String, dynamic> json) => _$GiftExchangeFromJson(json);

@override final  String id;
@override final  String coupleId;
@override final  String userId;
@override final  String giftId;
@override final  String giftName;
@override@JsonKey() final  int pointsCost;
@override@JsonKey() final  int quantity;
@override@JsonKey() final  ExchangeStatus status;
@override final  String? cancelReason;
@override final  String? confirmedAt;
@override final  String? receivedAt;
@override final  String createdAt;
@override final  String updatedAt;

/// Create a copy of GiftExchange
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$GiftExchangeCopyWith<_GiftExchange> get copyWith => __$GiftExchangeCopyWithImpl<_GiftExchange>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$GiftExchangeToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _GiftExchange&&(identical(other.id, id) || other.id == id)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.giftId, giftId) || other.giftId == giftId)&&(identical(other.giftName, giftName) || other.giftName == giftName)&&(identical(other.pointsCost, pointsCost) || other.pointsCost == pointsCost)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.status, status) || other.status == status)&&(identical(other.cancelReason, cancelReason) || other.cancelReason == cancelReason)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.receivedAt, receivedAt) || other.receivedAt == receivedAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coupleId,userId,giftId,giftName,pointsCost,quantity,status,cancelReason,confirmedAt,receivedAt,createdAt,updatedAt);

@override
String toString() {
  return 'GiftExchange(id: $id, coupleId: $coupleId, userId: $userId, giftId: $giftId, giftName: $giftName, pointsCost: $pointsCost, quantity: $quantity, status: $status, cancelReason: $cancelReason, confirmedAt: $confirmedAt, receivedAt: $receivedAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$GiftExchangeCopyWith<$Res> implements $GiftExchangeCopyWith<$Res> {
  factory _$GiftExchangeCopyWith(_GiftExchange value, $Res Function(_GiftExchange) _then) = __$GiftExchangeCopyWithImpl;
@override @useResult
$Res call({
 String id, String coupleId, String userId, String giftId, String giftName, int pointsCost, int quantity, ExchangeStatus status, String? cancelReason, String? confirmedAt, String? receivedAt, String createdAt, String updatedAt
});




}
/// @nodoc
class __$GiftExchangeCopyWithImpl<$Res>
    implements _$GiftExchangeCopyWith<$Res> {
  __$GiftExchangeCopyWithImpl(this._self, this._then);

  final _GiftExchange _self;
  final $Res Function(_GiftExchange) _then;

/// Create a copy of GiftExchange
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? coupleId = null,Object? userId = null,Object? giftId = null,Object? giftName = null,Object? pointsCost = null,Object? quantity = null,Object? status = null,Object? cancelReason = freezed,Object? confirmedAt = freezed,Object? receivedAt = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_GiftExchange(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,giftId: null == giftId ? _self.giftId : giftId // ignore: cast_nullable_to_non_nullable
as String,giftName: null == giftName ? _self.giftName : giftName // ignore: cast_nullable_to_non_nullable
as String,pointsCost: null == pointsCost ? _self.pointsCost : pointsCost // ignore: cast_nullable_to_non_nullable
as int,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as ExchangeStatus,cancelReason: freezed == cancelReason ? _self.cancelReason : cancelReason // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as String?,receivedAt: freezed == receivedAt ? _self.receivedAt : receivedAt // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
