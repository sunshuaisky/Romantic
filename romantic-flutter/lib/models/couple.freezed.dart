// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'couple.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CoupleInfo {

 String get coupleId; String get partnerId; String? get anniversary; String get boundAt; String get userNickname; String get userAvatar; String get partnerNickname; String get partnerAvatar;
/// Create a copy of CoupleInfo
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CoupleInfoCopyWith<CoupleInfo> get copyWith => _$CoupleInfoCopyWithImpl<CoupleInfo>(this as CoupleInfo, _$identity);

  /// Serializes this CoupleInfo to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CoupleInfo&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.partnerId, partnerId) || other.partnerId == partnerId)&&(identical(other.anniversary, anniversary) || other.anniversary == anniversary)&&(identical(other.boundAt, boundAt) || other.boundAt == boundAt)&&(identical(other.userNickname, userNickname) || other.userNickname == userNickname)&&(identical(other.userAvatar, userAvatar) || other.userAvatar == userAvatar)&&(identical(other.partnerNickname, partnerNickname) || other.partnerNickname == partnerNickname)&&(identical(other.partnerAvatar, partnerAvatar) || other.partnerAvatar == partnerAvatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,coupleId,partnerId,anniversary,boundAt,userNickname,userAvatar,partnerNickname,partnerAvatar);

@override
String toString() {
  return 'CoupleInfo(coupleId: $coupleId, partnerId: $partnerId, anniversary: $anniversary, boundAt: $boundAt, userNickname: $userNickname, userAvatar: $userAvatar, partnerNickname: $partnerNickname, partnerAvatar: $partnerAvatar)';
}


}

/// @nodoc
abstract mixin class $CoupleInfoCopyWith<$Res>  {
  factory $CoupleInfoCopyWith(CoupleInfo value, $Res Function(CoupleInfo) _then) = _$CoupleInfoCopyWithImpl;
@useResult
$Res call({
 String coupleId, String partnerId, String? anniversary, String boundAt, String userNickname, String userAvatar, String partnerNickname, String partnerAvatar
});




}
/// @nodoc
class _$CoupleInfoCopyWithImpl<$Res>
    implements $CoupleInfoCopyWith<$Res> {
  _$CoupleInfoCopyWithImpl(this._self, this._then);

  final CoupleInfo _self;
  final $Res Function(CoupleInfo) _then;

/// Create a copy of CoupleInfo
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? coupleId = null,Object? partnerId = null,Object? anniversary = freezed,Object? boundAt = null,Object? userNickname = null,Object? userAvatar = null,Object? partnerNickname = null,Object? partnerAvatar = null,}) {
  return _then(_self.copyWith(
coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,partnerId: null == partnerId ? _self.partnerId : partnerId // ignore: cast_nullable_to_non_nullable
as String,anniversary: freezed == anniversary ? _self.anniversary : anniversary // ignore: cast_nullable_to_non_nullable
as String?,boundAt: null == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as String,userNickname: null == userNickname ? _self.userNickname : userNickname // ignore: cast_nullable_to_non_nullable
as String,userAvatar: null == userAvatar ? _self.userAvatar : userAvatar // ignore: cast_nullable_to_non_nullable
as String,partnerNickname: null == partnerNickname ? _self.partnerNickname : partnerNickname // ignore: cast_nullable_to_non_nullable
as String,partnerAvatar: null == partnerAvatar ? _self.partnerAvatar : partnerAvatar // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [CoupleInfo].
extension CoupleInfoPatterns on CoupleInfo {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CoupleInfo value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CoupleInfo() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CoupleInfo value)  $default,){
final _that = this;
switch (_that) {
case _CoupleInfo():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CoupleInfo value)?  $default,){
final _that = this;
switch (_that) {
case _CoupleInfo() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String coupleId,  String partnerId,  String? anniversary,  String boundAt,  String userNickname,  String userAvatar,  String partnerNickname,  String partnerAvatar)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CoupleInfo() when $default != null:
return $default(_that.coupleId,_that.partnerId,_that.anniversary,_that.boundAt,_that.userNickname,_that.userAvatar,_that.partnerNickname,_that.partnerAvatar);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String coupleId,  String partnerId,  String? anniversary,  String boundAt,  String userNickname,  String userAvatar,  String partnerNickname,  String partnerAvatar)  $default,) {final _that = this;
switch (_that) {
case _CoupleInfo():
return $default(_that.coupleId,_that.partnerId,_that.anniversary,_that.boundAt,_that.userNickname,_that.userAvatar,_that.partnerNickname,_that.partnerAvatar);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String coupleId,  String partnerId,  String? anniversary,  String boundAt,  String userNickname,  String userAvatar,  String partnerNickname,  String partnerAvatar)?  $default,) {final _that = this;
switch (_that) {
case _CoupleInfo() when $default != null:
return $default(_that.coupleId,_that.partnerId,_that.anniversary,_that.boundAt,_that.userNickname,_that.userAvatar,_that.partnerNickname,_that.partnerAvatar);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CoupleInfo implements CoupleInfo {
  const _CoupleInfo({required this.coupleId, required this.partnerId, this.anniversary, required this.boundAt, this.userNickname = '', this.userAvatar = '', this.partnerNickname = '', this.partnerAvatar = ''});
  factory _CoupleInfo.fromJson(Map<String, dynamic> json) => _$CoupleInfoFromJson(json);

@override final  String coupleId;
@override final  String partnerId;
@override final  String? anniversary;
@override final  String boundAt;
@override@JsonKey() final  String userNickname;
@override@JsonKey() final  String userAvatar;
@override@JsonKey() final  String partnerNickname;
@override@JsonKey() final  String partnerAvatar;

/// Create a copy of CoupleInfo
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CoupleInfoCopyWith<_CoupleInfo> get copyWith => __$CoupleInfoCopyWithImpl<_CoupleInfo>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CoupleInfoToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CoupleInfo&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.partnerId, partnerId) || other.partnerId == partnerId)&&(identical(other.anniversary, anniversary) || other.anniversary == anniversary)&&(identical(other.boundAt, boundAt) || other.boundAt == boundAt)&&(identical(other.userNickname, userNickname) || other.userNickname == userNickname)&&(identical(other.userAvatar, userAvatar) || other.userAvatar == userAvatar)&&(identical(other.partnerNickname, partnerNickname) || other.partnerNickname == partnerNickname)&&(identical(other.partnerAvatar, partnerAvatar) || other.partnerAvatar == partnerAvatar));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,coupleId,partnerId,anniversary,boundAt,userNickname,userAvatar,partnerNickname,partnerAvatar);

@override
String toString() {
  return 'CoupleInfo(coupleId: $coupleId, partnerId: $partnerId, anniversary: $anniversary, boundAt: $boundAt, userNickname: $userNickname, userAvatar: $userAvatar, partnerNickname: $partnerNickname, partnerAvatar: $partnerAvatar)';
}


}

/// @nodoc
abstract mixin class _$CoupleInfoCopyWith<$Res> implements $CoupleInfoCopyWith<$Res> {
  factory _$CoupleInfoCopyWith(_CoupleInfo value, $Res Function(_CoupleInfo) _then) = __$CoupleInfoCopyWithImpl;
@override @useResult
$Res call({
 String coupleId, String partnerId, String? anniversary, String boundAt, String userNickname, String userAvatar, String partnerNickname, String partnerAvatar
});




}
/// @nodoc
class __$CoupleInfoCopyWithImpl<$Res>
    implements _$CoupleInfoCopyWith<$Res> {
  __$CoupleInfoCopyWithImpl(this._self, this._then);

  final _CoupleInfo _self;
  final $Res Function(_CoupleInfo) _then;

/// Create a copy of CoupleInfo
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? coupleId = null,Object? partnerId = null,Object? anniversary = freezed,Object? boundAt = null,Object? userNickname = null,Object? userAvatar = null,Object? partnerNickname = null,Object? partnerAvatar = null,}) {
  return _then(_CoupleInfo(
coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,partnerId: null == partnerId ? _self.partnerId : partnerId // ignore: cast_nullable_to_non_nullable
as String,anniversary: freezed == anniversary ? _self.anniversary : anniversary // ignore: cast_nullable_to_non_nullable
as String?,boundAt: null == boundAt ? _self.boundAt : boundAt // ignore: cast_nullable_to_non_nullable
as String,userNickname: null == userNickname ? _self.userNickname : userNickname // ignore: cast_nullable_to_non_nullable
as String,userAvatar: null == userAvatar ? _self.userAvatar : userAvatar // ignore: cast_nullable_to_non_nullable
as String,partnerNickname: null == partnerNickname ? _self.partnerNickname : partnerNickname // ignore: cast_nullable_to_non_nullable
as String,partnerAvatar: null == partnerAvatar ? _self.partnerAvatar : partnerAvatar // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$InviteResult {

 String get inviteCode; String get expiresAt;
/// Create a copy of InviteResult
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InviteResultCopyWith<InviteResult> get copyWith => _$InviteResultCopyWithImpl<InviteResult>(this as InviteResult, _$identity);

  /// Serializes this InviteResult to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InviteResult&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,inviteCode,expiresAt);

@override
String toString() {
  return 'InviteResult(inviteCode: $inviteCode, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class $InviteResultCopyWith<$Res>  {
  factory $InviteResultCopyWith(InviteResult value, $Res Function(InviteResult) _then) = _$InviteResultCopyWithImpl;
@useResult
$Res call({
 String inviteCode, String expiresAt
});




}
/// @nodoc
class _$InviteResultCopyWithImpl<$Res>
    implements $InviteResultCopyWith<$Res> {
  _$InviteResultCopyWithImpl(this._self, this._then);

  final InviteResult _self;
  final $Res Function(InviteResult) _then;

/// Create a copy of InviteResult
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? inviteCode = null,Object? expiresAt = null,}) {
  return _then(_self.copyWith(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [InviteResult].
extension InviteResultPatterns on InviteResult {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InviteResult value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InviteResult() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InviteResult value)  $default,){
final _that = this;
switch (_that) {
case _InviteResult():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InviteResult value)?  $default,){
final _that = this;
switch (_that) {
case _InviteResult() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String inviteCode,  String expiresAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InviteResult() when $default != null:
return $default(_that.inviteCode,_that.expiresAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String inviteCode,  String expiresAt)  $default,) {final _that = this;
switch (_that) {
case _InviteResult():
return $default(_that.inviteCode,_that.expiresAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String inviteCode,  String expiresAt)?  $default,) {final _that = this;
switch (_that) {
case _InviteResult() when $default != null:
return $default(_that.inviteCode,_that.expiresAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InviteResult implements InviteResult {
  const _InviteResult({required this.inviteCode, required this.expiresAt});
  factory _InviteResult.fromJson(Map<String, dynamic> json) => _$InviteResultFromJson(json);

@override final  String inviteCode;
@override final  String expiresAt;

/// Create a copy of InviteResult
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InviteResultCopyWith<_InviteResult> get copyWith => __$InviteResultCopyWithImpl<_InviteResult>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InviteResultToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _InviteResult&&(identical(other.inviteCode, inviteCode) || other.inviteCode == inviteCode)&&(identical(other.expiresAt, expiresAt) || other.expiresAt == expiresAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,inviteCode,expiresAt);

@override
String toString() {
  return 'InviteResult(inviteCode: $inviteCode, expiresAt: $expiresAt)';
}


}

/// @nodoc
abstract mixin class _$InviteResultCopyWith<$Res> implements $InviteResultCopyWith<$Res> {
  factory _$InviteResultCopyWith(_InviteResult value, $Res Function(_InviteResult) _then) = __$InviteResultCopyWithImpl;
@override @useResult
$Res call({
 String inviteCode, String expiresAt
});




}
/// @nodoc
class __$InviteResultCopyWithImpl<$Res>
    implements _$InviteResultCopyWith<$Res> {
  __$InviteResultCopyWithImpl(this._self, this._then);

  final _InviteResult _self;
  final $Res Function(_InviteResult) _then;

/// Create a copy of InviteResult
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? inviteCode = null,Object? expiresAt = null,}) {
  return _then(_InviteResult(
inviteCode: null == inviteCode ? _self.inviteCode : inviteCode // ignore: cast_nullable_to_non_nullable
as String,expiresAt: null == expiresAt ? _self.expiresAt : expiresAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
