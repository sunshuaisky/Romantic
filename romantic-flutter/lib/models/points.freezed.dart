// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'points.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$PointsBalance {

 int get balance; int get totalEarned; int get totalSpent;
/// Create a copy of PointsBalance
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PointsBalanceCopyWith<PointsBalance> get copyWith => _$PointsBalanceCopyWithImpl<PointsBalance>(this as PointsBalance, _$identity);

  /// Serializes this PointsBalance to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PointsBalance&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.totalEarned, totalEarned) || other.totalEarned == totalEarned)&&(identical(other.totalSpent, totalSpent) || other.totalSpent == totalSpent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,balance,totalEarned,totalSpent);

@override
String toString() {
  return 'PointsBalance(balance: $balance, totalEarned: $totalEarned, totalSpent: $totalSpent)';
}


}

/// @nodoc
abstract mixin class $PointsBalanceCopyWith<$Res>  {
  factory $PointsBalanceCopyWith(PointsBalance value, $Res Function(PointsBalance) _then) = _$PointsBalanceCopyWithImpl;
@useResult
$Res call({
 int balance, int totalEarned, int totalSpent
});




}
/// @nodoc
class _$PointsBalanceCopyWithImpl<$Res>
    implements $PointsBalanceCopyWith<$Res> {
  _$PointsBalanceCopyWithImpl(this._self, this._then);

  final PointsBalance _self;
  final $Res Function(PointsBalance) _then;

/// Create a copy of PointsBalance
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? balance = null,Object? totalEarned = null,Object? totalSpent = null,}) {
  return _then(_self.copyWith(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,totalEarned: null == totalEarned ? _self.totalEarned : totalEarned // ignore: cast_nullable_to_non_nullable
as int,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PointsBalance].
extension PointsBalancePatterns on PointsBalance {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PointsBalance value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PointsBalance() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PointsBalance value)  $default,){
final _that = this;
switch (_that) {
case _PointsBalance():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PointsBalance value)?  $default,){
final _that = this;
switch (_that) {
case _PointsBalance() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int balance,  int totalEarned,  int totalSpent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PointsBalance() when $default != null:
return $default(_that.balance,_that.totalEarned,_that.totalSpent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int balance,  int totalEarned,  int totalSpent)  $default,) {final _that = this;
switch (_that) {
case _PointsBalance():
return $default(_that.balance,_that.totalEarned,_that.totalSpent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int balance,  int totalEarned,  int totalSpent)?  $default,) {final _that = this;
switch (_that) {
case _PointsBalance() when $default != null:
return $default(_that.balance,_that.totalEarned,_that.totalSpent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PointsBalance implements PointsBalance {
  const _PointsBalance({this.balance = 0, this.totalEarned = 0, this.totalSpent = 0});
  factory _PointsBalance.fromJson(Map<String, dynamic> json) => _$PointsBalanceFromJson(json);

@override@JsonKey() final  int balance;
@override@JsonKey() final  int totalEarned;
@override@JsonKey() final  int totalSpent;

/// Create a copy of PointsBalance
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PointsBalanceCopyWith<_PointsBalance> get copyWith => __$PointsBalanceCopyWithImpl<_PointsBalance>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PointsBalanceToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PointsBalance&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.totalEarned, totalEarned) || other.totalEarned == totalEarned)&&(identical(other.totalSpent, totalSpent) || other.totalSpent == totalSpent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,balance,totalEarned,totalSpent);

@override
String toString() {
  return 'PointsBalance(balance: $balance, totalEarned: $totalEarned, totalSpent: $totalSpent)';
}


}

/// @nodoc
abstract mixin class _$PointsBalanceCopyWith<$Res> implements $PointsBalanceCopyWith<$Res> {
  factory _$PointsBalanceCopyWith(_PointsBalance value, $Res Function(_PointsBalance) _then) = __$PointsBalanceCopyWithImpl;
@override @useResult
$Res call({
 int balance, int totalEarned, int totalSpent
});




}
/// @nodoc
class __$PointsBalanceCopyWithImpl<$Res>
    implements _$PointsBalanceCopyWith<$Res> {
  __$PointsBalanceCopyWithImpl(this._self, this._then);

  final _PointsBalance _self;
  final $Res Function(_PointsBalance) _then;

/// Create a copy of PointsBalance
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? balance = null,Object? totalEarned = null,Object? totalSpent = null,}) {
  return _then(_PointsBalance(
balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,totalEarned: null == totalEarned ? _self.totalEarned : totalEarned // ignore: cast_nullable_to_non_nullable
as int,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$PointsRecord {

 String get id; String get userId; String get coupleId; PointsType get type; PointsSource get source; int get amount; int get balanceAfter; String? get referenceId; String get remark; String get createdAt;
/// Create a copy of PointsRecord
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PointsRecordCopyWith<PointsRecord> get copyWith => _$PointsRecordCopyWithImpl<PointsRecord>(this as PointsRecord, _$identity);

  /// Serializes this PointsRecord to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PointsRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.type, type) || other.type == type)&&(identical(other.source, source) || other.source == source)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.balanceAfter, balanceAfter) || other.balanceAfter == balanceAfter)&&(identical(other.referenceId, referenceId) || other.referenceId == referenceId)&&(identical(other.remark, remark) || other.remark == remark)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,coupleId,type,source,amount,balanceAfter,referenceId,remark,createdAt);

@override
String toString() {
  return 'PointsRecord(id: $id, userId: $userId, coupleId: $coupleId, type: $type, source: $source, amount: $amount, balanceAfter: $balanceAfter, referenceId: $referenceId, remark: $remark, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class $PointsRecordCopyWith<$Res>  {
  factory $PointsRecordCopyWith(PointsRecord value, $Res Function(PointsRecord) _then) = _$PointsRecordCopyWithImpl;
@useResult
$Res call({
 String id, String userId, String coupleId, PointsType type, PointsSource source, int amount, int balanceAfter, String? referenceId, String remark, String createdAt
});




}
/// @nodoc
class _$PointsRecordCopyWithImpl<$Res>
    implements $PointsRecordCopyWith<$Res> {
  _$PointsRecordCopyWithImpl(this._self, this._then);

  final PointsRecord _self;
  final $Res Function(PointsRecord) _then;

/// Create a copy of PointsRecord
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? userId = null,Object? coupleId = null,Object? type = null,Object? source = null,Object? amount = null,Object? balanceAfter = null,Object? referenceId = freezed,Object? remark = null,Object? createdAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PointsType,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PointsSource,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,balanceAfter: null == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as int,referenceId: freezed == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String?,remark: null == remark ? _self.remark : remark // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [PointsRecord].
extension PointsRecordPatterns on PointsRecord {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PointsRecord value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PointsRecord() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PointsRecord value)  $default,){
final _that = this;
switch (_that) {
case _PointsRecord():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PointsRecord value)?  $default,){
final _that = this;
switch (_that) {
case _PointsRecord() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String userId,  String coupleId,  PointsType type,  PointsSource source,  int amount,  int balanceAfter,  String? referenceId,  String remark,  String createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PointsRecord() when $default != null:
return $default(_that.id,_that.userId,_that.coupleId,_that.type,_that.source,_that.amount,_that.balanceAfter,_that.referenceId,_that.remark,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String userId,  String coupleId,  PointsType type,  PointsSource source,  int amount,  int balanceAfter,  String? referenceId,  String remark,  String createdAt)  $default,) {final _that = this;
switch (_that) {
case _PointsRecord():
return $default(_that.id,_that.userId,_that.coupleId,_that.type,_that.source,_that.amount,_that.balanceAfter,_that.referenceId,_that.remark,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String userId,  String coupleId,  PointsType type,  PointsSource source,  int amount,  int balanceAfter,  String? referenceId,  String remark,  String createdAt)?  $default,) {final _that = this;
switch (_that) {
case _PointsRecord() when $default != null:
return $default(_that.id,_that.userId,_that.coupleId,_that.type,_that.source,_that.amount,_that.balanceAfter,_that.referenceId,_that.remark,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PointsRecord implements PointsRecord {
  const _PointsRecord({required this.id, required this.userId, required this.coupleId, required this.type, required this.source, required this.amount, required this.balanceAfter, this.referenceId, this.remark = '', required this.createdAt});
  factory _PointsRecord.fromJson(Map<String, dynamic> json) => _$PointsRecordFromJson(json);

@override final  String id;
@override final  String userId;
@override final  String coupleId;
@override final  PointsType type;
@override final  PointsSource source;
@override final  int amount;
@override final  int balanceAfter;
@override final  String? referenceId;
@override@JsonKey() final  String remark;
@override final  String createdAt;

/// Create a copy of PointsRecord
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PointsRecordCopyWith<_PointsRecord> get copyWith => __$PointsRecordCopyWithImpl<_PointsRecord>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PointsRecordToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PointsRecord&&(identical(other.id, id) || other.id == id)&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.type, type) || other.type == type)&&(identical(other.source, source) || other.source == source)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.balanceAfter, balanceAfter) || other.balanceAfter == balanceAfter)&&(identical(other.referenceId, referenceId) || other.referenceId == referenceId)&&(identical(other.remark, remark) || other.remark == remark)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,userId,coupleId,type,source,amount,balanceAfter,referenceId,remark,createdAt);

@override
String toString() {
  return 'PointsRecord(id: $id, userId: $userId, coupleId: $coupleId, type: $type, source: $source, amount: $amount, balanceAfter: $balanceAfter, referenceId: $referenceId, remark: $remark, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$PointsRecordCopyWith<$Res> implements $PointsRecordCopyWith<$Res> {
  factory _$PointsRecordCopyWith(_PointsRecord value, $Res Function(_PointsRecord) _then) = __$PointsRecordCopyWithImpl;
@override @useResult
$Res call({
 String id, String userId, String coupleId, PointsType type, PointsSource source, int amount, int balanceAfter, String? referenceId, String remark, String createdAt
});




}
/// @nodoc
class __$PointsRecordCopyWithImpl<$Res>
    implements _$PointsRecordCopyWith<$Res> {
  __$PointsRecordCopyWithImpl(this._self, this._then);

  final _PointsRecord _self;
  final $Res Function(_PointsRecord) _then;

/// Create a copy of PointsRecord
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? userId = null,Object? coupleId = null,Object? type = null,Object? source = null,Object? amount = null,Object? balanceAfter = null,Object? referenceId = freezed,Object? remark = null,Object? createdAt = null,}) {
  return _then(_PointsRecord(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PointsType,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PointsSource,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as int,balanceAfter: null == balanceAfter ? _self.balanceAfter : balanceAfter // ignore: cast_nullable_to_non_nullable
as int,referenceId: freezed == referenceId ? _self.referenceId : referenceId // ignore: cast_nullable_to_non_nullable
as String?,remark: null == remark ? _self.remark : remark // ignore: cast_nullable_to_non_nullable
as String,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$PointsRanking {

 String get userId; int get balance; int get totalEarned; int get totalSpent;
/// Create a copy of PointsRanking
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$PointsRankingCopyWith<PointsRanking> get copyWith => _$PointsRankingCopyWithImpl<PointsRanking>(this as PointsRanking, _$identity);

  /// Serializes this PointsRanking to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is PointsRanking&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.totalEarned, totalEarned) || other.totalEarned == totalEarned)&&(identical(other.totalSpent, totalSpent) || other.totalSpent == totalSpent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,balance,totalEarned,totalSpent);

@override
String toString() {
  return 'PointsRanking(userId: $userId, balance: $balance, totalEarned: $totalEarned, totalSpent: $totalSpent)';
}


}

/// @nodoc
abstract mixin class $PointsRankingCopyWith<$Res>  {
  factory $PointsRankingCopyWith(PointsRanking value, $Res Function(PointsRanking) _then) = _$PointsRankingCopyWithImpl;
@useResult
$Res call({
 String userId, int balance, int totalEarned, int totalSpent
});




}
/// @nodoc
class _$PointsRankingCopyWithImpl<$Res>
    implements $PointsRankingCopyWith<$Res> {
  _$PointsRankingCopyWithImpl(this._self, this._then);

  final PointsRanking _self;
  final $Res Function(PointsRanking) _then;

/// Create a copy of PointsRanking
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? userId = null,Object? balance = null,Object? totalEarned = null,Object? totalSpent = null,}) {
  return _then(_self.copyWith(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,totalEarned: null == totalEarned ? _self.totalEarned : totalEarned // ignore: cast_nullable_to_non_nullable
as int,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [PointsRanking].
extension PointsRankingPatterns on PointsRanking {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _PointsRanking value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _PointsRanking() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _PointsRanking value)  $default,){
final _that = this;
switch (_that) {
case _PointsRanking():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _PointsRanking value)?  $default,){
final _that = this;
switch (_that) {
case _PointsRanking() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String userId,  int balance,  int totalEarned,  int totalSpent)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _PointsRanking() when $default != null:
return $default(_that.userId,_that.balance,_that.totalEarned,_that.totalSpent);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String userId,  int balance,  int totalEarned,  int totalSpent)  $default,) {final _that = this;
switch (_that) {
case _PointsRanking():
return $default(_that.userId,_that.balance,_that.totalEarned,_that.totalSpent);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String userId,  int balance,  int totalEarned,  int totalSpent)?  $default,) {final _that = this;
switch (_that) {
case _PointsRanking() when $default != null:
return $default(_that.userId,_that.balance,_that.totalEarned,_that.totalSpent);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _PointsRanking implements PointsRanking {
  const _PointsRanking({required this.userId, this.balance = 0, this.totalEarned = 0, this.totalSpent = 0});
  factory _PointsRanking.fromJson(Map<String, dynamic> json) => _$PointsRankingFromJson(json);

@override final  String userId;
@override@JsonKey() final  int balance;
@override@JsonKey() final  int totalEarned;
@override@JsonKey() final  int totalSpent;

/// Create a copy of PointsRanking
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$PointsRankingCopyWith<_PointsRanking> get copyWith => __$PointsRankingCopyWithImpl<_PointsRanking>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$PointsRankingToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _PointsRanking&&(identical(other.userId, userId) || other.userId == userId)&&(identical(other.balance, balance) || other.balance == balance)&&(identical(other.totalEarned, totalEarned) || other.totalEarned == totalEarned)&&(identical(other.totalSpent, totalSpent) || other.totalSpent == totalSpent));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,userId,balance,totalEarned,totalSpent);

@override
String toString() {
  return 'PointsRanking(userId: $userId, balance: $balance, totalEarned: $totalEarned, totalSpent: $totalSpent)';
}


}

/// @nodoc
abstract mixin class _$PointsRankingCopyWith<$Res> implements $PointsRankingCopyWith<$Res> {
  factory _$PointsRankingCopyWith(_PointsRanking value, $Res Function(_PointsRanking) _then) = __$PointsRankingCopyWithImpl;
@override @useResult
$Res call({
 String userId, int balance, int totalEarned, int totalSpent
});




}
/// @nodoc
class __$PointsRankingCopyWithImpl<$Res>
    implements _$PointsRankingCopyWith<$Res> {
  __$PointsRankingCopyWithImpl(this._self, this._then);

  final _PointsRanking _self;
  final $Res Function(_PointsRanking) _then;

/// Create a copy of PointsRanking
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? userId = null,Object? balance = null,Object? totalEarned = null,Object? totalSpent = null,}) {
  return _then(_PointsRanking(
userId: null == userId ? _self.userId : userId // ignore: cast_nullable_to_non_nullable
as String,balance: null == balance ? _self.balance : balance // ignore: cast_nullable_to_non_nullable
as int,totalEarned: null == totalEarned ? _self.totalEarned : totalEarned // ignore: cast_nullable_to_non_nullable
as int,totalSpent: null == totalSpent ? _self.totalSpent : totalSpent // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$QueryPointsParams {

 int? get page; int? get pageSize; PointsType? get type; PointsSource? get source;
/// Create a copy of QueryPointsParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QueryPointsParamsCopyWith<QueryPointsParams> get copyWith => _$QueryPointsParamsCopyWithImpl<QueryPointsParams>(this as QueryPointsParams, _$identity);

  /// Serializes this QueryPointsParams to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QueryPointsParams&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.type, type) || other.type == type)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,page,pageSize,type,source);

@override
String toString() {
  return 'QueryPointsParams(page: $page, pageSize: $pageSize, type: $type, source: $source)';
}


}

/// @nodoc
abstract mixin class $QueryPointsParamsCopyWith<$Res>  {
  factory $QueryPointsParamsCopyWith(QueryPointsParams value, $Res Function(QueryPointsParams) _then) = _$QueryPointsParamsCopyWithImpl;
@useResult
$Res call({
 int? page, int? pageSize, PointsType? type, PointsSource? source
});




}
/// @nodoc
class _$QueryPointsParamsCopyWithImpl<$Res>
    implements $QueryPointsParamsCopyWith<$Res> {
  _$QueryPointsParamsCopyWithImpl(this._self, this._then);

  final QueryPointsParams _self;
  final $Res Function(QueryPointsParams) _then;

/// Create a copy of QueryPointsParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = freezed,Object? pageSize = freezed,Object? type = freezed,Object? source = freezed,}) {
  return _then(_self.copyWith(
page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,pageSize: freezed == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PointsType?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PointsSource?,
  ));
}

}


/// Adds pattern-matching-related methods to [QueryPointsParams].
extension QueryPointsParamsPatterns on QueryPointsParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QueryPointsParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QueryPointsParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QueryPointsParams value)  $default,){
final _that = this;
switch (_that) {
case _QueryPointsParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QueryPointsParams value)?  $default,){
final _that = this;
switch (_that) {
case _QueryPointsParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? page,  int? pageSize,  PointsType? type,  PointsSource? source)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QueryPointsParams() when $default != null:
return $default(_that.page,_that.pageSize,_that.type,_that.source);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? page,  int? pageSize,  PointsType? type,  PointsSource? source)  $default,) {final _that = this;
switch (_that) {
case _QueryPointsParams():
return $default(_that.page,_that.pageSize,_that.type,_that.source);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? page,  int? pageSize,  PointsType? type,  PointsSource? source)?  $default,) {final _that = this;
switch (_that) {
case _QueryPointsParams() when $default != null:
return $default(_that.page,_that.pageSize,_that.type,_that.source);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QueryPointsParams implements QueryPointsParams {
  const _QueryPointsParams({this.page, this.pageSize, this.type, this.source});
  factory _QueryPointsParams.fromJson(Map<String, dynamic> json) => _$QueryPointsParamsFromJson(json);

@override final  int? page;
@override final  int? pageSize;
@override final  PointsType? type;
@override final  PointsSource? source;

/// Create a copy of QueryPointsParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueryPointsParamsCopyWith<_QueryPointsParams> get copyWith => __$QueryPointsParamsCopyWithImpl<_QueryPointsParams>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QueryPointsParamsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueryPointsParams&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.type, type) || other.type == type)&&(identical(other.source, source) || other.source == source));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,page,pageSize,type,source);

@override
String toString() {
  return 'QueryPointsParams(page: $page, pageSize: $pageSize, type: $type, source: $source)';
}


}

/// @nodoc
abstract mixin class _$QueryPointsParamsCopyWith<$Res> implements $QueryPointsParamsCopyWith<$Res> {
  factory _$QueryPointsParamsCopyWith(_QueryPointsParams value, $Res Function(_QueryPointsParams) _then) = __$QueryPointsParamsCopyWithImpl;
@override @useResult
$Res call({
 int? page, int? pageSize, PointsType? type, PointsSource? source
});




}
/// @nodoc
class __$QueryPointsParamsCopyWithImpl<$Res>
    implements _$QueryPointsParamsCopyWith<$Res> {
  __$QueryPointsParamsCopyWithImpl(this._self, this._then);

  final _QueryPointsParams _self;
  final $Res Function(_QueryPointsParams) _then;

/// Create a copy of QueryPointsParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = freezed,Object? pageSize = freezed,Object? type = freezed,Object? source = freezed,}) {
  return _then(_QueryPointsParams(
page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,pageSize: freezed == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int?,type: freezed == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as PointsType?,source: freezed == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as PointsSource?,
  ));
}


}

// dart format on
