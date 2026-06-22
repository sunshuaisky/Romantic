// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'task.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$Task {

 String get id; String get coupleId; String get creatorId; String get assigneeId; String get title; String? get description; TaskCategory get category; int get points; TaskStatus get status; String? get deadline; String? get completedAt; String? get confirmedAt; String? get rejectReason; String get createdAt; String get updatedAt;
/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskCopyWith<Task> get copyWith => _$TaskCopyWithImpl<Task>(this as Task, _$identity);

  /// Serializes this Task to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is Task&&(identical(other.id, id) || other.id == id)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.points, points) || other.points == points)&&(identical(other.status, status) || other.status == status)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.rejectReason, rejectReason) || other.rejectReason == rejectReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coupleId,creatorId,assigneeId,title,description,category,points,status,deadline,completedAt,confirmedAt,rejectReason,createdAt,updatedAt);

@override
String toString() {
  return 'Task(id: $id, coupleId: $coupleId, creatorId: $creatorId, assigneeId: $assigneeId, title: $title, description: $description, category: $category, points: $points, status: $status, deadline: $deadline, completedAt: $completedAt, confirmedAt: $confirmedAt, rejectReason: $rejectReason, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class $TaskCopyWith<$Res>  {
  factory $TaskCopyWith(Task value, $Res Function(Task) _then) = _$TaskCopyWithImpl;
@useResult
$Res call({
 String id, String coupleId, String creatorId, String assigneeId, String title, String? description, TaskCategory category, int points, TaskStatus status, String? deadline, String? completedAt, String? confirmedAt, String? rejectReason, String createdAt, String updatedAt
});




}
/// @nodoc
class _$TaskCopyWithImpl<$Res>
    implements $TaskCopyWith<$Res> {
  _$TaskCopyWithImpl(this._self, this._then);

  final Task _self;
  final $Res Function(Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? coupleId = null,Object? creatorId = null,Object? assigneeId = null,Object? title = null,Object? description = freezed,Object? category = null,Object? points = null,Object? status = null,Object? deadline = freezed,Object? completedAt = freezed,Object? confirmedAt = freezed,Object? rejectReason = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as String?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [Task].
extension TaskPatterns on Task {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _Task value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _Task() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _Task value)  $default,){
final _that = this;
switch (_that) {
case _Task():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _Task value)?  $default,){
final _that = this;
switch (_that) {
case _Task() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String coupleId,  String creatorId,  String assigneeId,  String title,  String? description,  TaskCategory category,  int points,  TaskStatus status,  String? deadline,  String? completedAt,  String? confirmedAt,  String? rejectReason,  String createdAt,  String updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.coupleId,_that.creatorId,_that.assigneeId,_that.title,_that.description,_that.category,_that.points,_that.status,_that.deadline,_that.completedAt,_that.confirmedAt,_that.rejectReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String coupleId,  String creatorId,  String assigneeId,  String title,  String? description,  TaskCategory category,  int points,  TaskStatus status,  String? deadline,  String? completedAt,  String? confirmedAt,  String? rejectReason,  String createdAt,  String updatedAt)  $default,) {final _that = this;
switch (_that) {
case _Task():
return $default(_that.id,_that.coupleId,_that.creatorId,_that.assigneeId,_that.title,_that.description,_that.category,_that.points,_that.status,_that.deadline,_that.completedAt,_that.confirmedAt,_that.rejectReason,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String coupleId,  String creatorId,  String assigneeId,  String title,  String? description,  TaskCategory category,  int points,  TaskStatus status,  String? deadline,  String? completedAt,  String? confirmedAt,  String? rejectReason,  String createdAt,  String updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _Task() when $default != null:
return $default(_that.id,_that.coupleId,_that.creatorId,_that.assigneeId,_that.title,_that.description,_that.category,_that.points,_that.status,_that.deadline,_that.completedAt,_that.confirmedAt,_that.rejectReason,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _Task implements Task {
  const _Task({required this.id, required this.coupleId, required this.creatorId, required this.assigneeId, required this.title, this.description, this.category = TaskCategory.custom, this.points = 0, this.status = TaskStatus.pending, this.deadline, this.completedAt, this.confirmedAt, this.rejectReason, required this.createdAt, required this.updatedAt});
  factory _Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);

@override final  String id;
@override final  String coupleId;
@override final  String creatorId;
@override final  String assigneeId;
@override final  String title;
@override final  String? description;
@override@JsonKey() final  TaskCategory category;
@override@JsonKey() final  int points;
@override@JsonKey() final  TaskStatus status;
@override final  String? deadline;
@override final  String? completedAt;
@override final  String? confirmedAt;
@override final  String? rejectReason;
@override final  String createdAt;
@override final  String updatedAt;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskCopyWith<_Task> get copyWith => __$TaskCopyWithImpl<_Task>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _Task&&(identical(other.id, id) || other.id == id)&&(identical(other.coupleId, coupleId) || other.coupleId == coupleId)&&(identical(other.creatorId, creatorId) || other.creatorId == creatorId)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.points, points) || other.points == points)&&(identical(other.status, status) || other.status == status)&&(identical(other.deadline, deadline) || other.deadline == deadline)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.confirmedAt, confirmedAt) || other.confirmedAt == confirmedAt)&&(identical(other.rejectReason, rejectReason) || other.rejectReason == rejectReason)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,id,coupleId,creatorId,assigneeId,title,description,category,points,status,deadline,completedAt,confirmedAt,rejectReason,createdAt,updatedAt);

@override
String toString() {
  return 'Task(id: $id, coupleId: $coupleId, creatorId: $creatorId, assigneeId: $assigneeId, title: $title, description: $description, category: $category, points: $points, status: $status, deadline: $deadline, completedAt: $completedAt, confirmedAt: $confirmedAt, rejectReason: $rejectReason, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TaskCopyWith<$Res> implements $TaskCopyWith<$Res> {
  factory _$TaskCopyWith(_Task value, $Res Function(_Task) _then) = __$TaskCopyWithImpl;
@override @useResult
$Res call({
 String id, String coupleId, String creatorId, String assigneeId, String title, String? description, TaskCategory category, int points, TaskStatus status, String? deadline, String? completedAt, String? confirmedAt, String? rejectReason, String createdAt, String updatedAt
});




}
/// @nodoc
class __$TaskCopyWithImpl<$Res>
    implements _$TaskCopyWith<$Res> {
  __$TaskCopyWithImpl(this._self, this._then);

  final _Task _self;
  final $Res Function(_Task) _then;

/// Create a copy of Task
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? coupleId = null,Object? creatorId = null,Object? assigneeId = null,Object? title = null,Object? description = freezed,Object? category = null,Object? points = null,Object? status = null,Object? deadline = freezed,Object? completedAt = freezed,Object? confirmedAt = freezed,Object? rejectReason = freezed,Object? createdAt = null,Object? updatedAt = null,}) {
  return _then(_Task(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,coupleId: null == coupleId ? _self.coupleId : coupleId // ignore: cast_nullable_to_non_nullable
as String,creatorId: null == creatorId ? _self.creatorId : creatorId // ignore: cast_nullable_to_non_nullable
as String,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory,points: null == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as String?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as String?,confirmedAt: freezed == confirmedAt ? _self.confirmedAt : confirmedAt // ignore: cast_nullable_to_non_nullable
as String?,rejectReason: freezed == rejectReason ? _self.rejectReason : rejectReason // ignore: cast_nullable_to_non_nullable
as String?,createdAt: null == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as String,updatedAt: null == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$CreateTaskParams {

 String get title; String? get description; TaskCategory? get category; int? get points; String get assigneeId; String? get deadline;
/// Create a copy of CreateTaskParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CreateTaskParamsCopyWith<CreateTaskParams> get copyWith => _$CreateTaskParamsCopyWithImpl<CreateTaskParams>(this as CreateTaskParams, _$identity);

  /// Serializes this CreateTaskParams to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CreateTaskParams&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.points, points) || other.points == points)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.deadline, deadline) || other.deadline == deadline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,description,category,points,assigneeId,deadline);

@override
String toString() {
  return 'CreateTaskParams(title: $title, description: $description, category: $category, points: $points, assigneeId: $assigneeId, deadline: $deadline)';
}


}

/// @nodoc
abstract mixin class $CreateTaskParamsCopyWith<$Res>  {
  factory $CreateTaskParamsCopyWith(CreateTaskParams value, $Res Function(CreateTaskParams) _then) = _$CreateTaskParamsCopyWithImpl;
@useResult
$Res call({
 String title, String? description, TaskCategory? category, int? points, String assigneeId, String? deadline
});




}
/// @nodoc
class _$CreateTaskParamsCopyWithImpl<$Res>
    implements $CreateTaskParamsCopyWith<$Res> {
  _$CreateTaskParamsCopyWithImpl(this._self, this._then);

  final CreateTaskParams _self;
  final $Res Function(CreateTaskParams) _then;

/// Create a copy of CreateTaskParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? title = null,Object? description = freezed,Object? category = freezed,Object? points = freezed,Object? assigneeId = null,Object? deadline = freezed,}) {
  return _then(_self.copyWith(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [CreateTaskParams].
extension CreateTaskParamsPatterns on CreateTaskParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CreateTaskParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CreateTaskParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CreateTaskParams value)  $default,){
final _that = this;
switch (_that) {
case _CreateTaskParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CreateTaskParams value)?  $default,){
final _that = this;
switch (_that) {
case _CreateTaskParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String title,  String? description,  TaskCategory? category,  int? points,  String assigneeId,  String? deadline)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CreateTaskParams() when $default != null:
return $default(_that.title,_that.description,_that.category,_that.points,_that.assigneeId,_that.deadline);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String title,  String? description,  TaskCategory? category,  int? points,  String assigneeId,  String? deadline)  $default,) {final _that = this;
switch (_that) {
case _CreateTaskParams():
return $default(_that.title,_that.description,_that.category,_that.points,_that.assigneeId,_that.deadline);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String title,  String? description,  TaskCategory? category,  int? points,  String assigneeId,  String? deadline)?  $default,) {final _that = this;
switch (_that) {
case _CreateTaskParams() when $default != null:
return $default(_that.title,_that.description,_that.category,_that.points,_that.assigneeId,_that.deadline);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CreateTaskParams implements CreateTaskParams {
  const _CreateTaskParams({required this.title, this.description, this.category, this.points, required this.assigneeId, this.deadline});
  factory _CreateTaskParams.fromJson(Map<String, dynamic> json) => _$CreateTaskParamsFromJson(json);

@override final  String title;
@override final  String? description;
@override final  TaskCategory? category;
@override final  int? points;
@override final  String assigneeId;
@override final  String? deadline;

/// Create a copy of CreateTaskParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CreateTaskParamsCopyWith<_CreateTaskParams> get copyWith => __$CreateTaskParamsCopyWithImpl<_CreateTaskParams>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CreateTaskParamsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _CreateTaskParams&&(identical(other.title, title) || other.title == title)&&(identical(other.description, description) || other.description == description)&&(identical(other.category, category) || other.category == category)&&(identical(other.points, points) || other.points == points)&&(identical(other.assigneeId, assigneeId) || other.assigneeId == assigneeId)&&(identical(other.deadline, deadline) || other.deadline == deadline));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,title,description,category,points,assigneeId,deadline);

@override
String toString() {
  return 'CreateTaskParams(title: $title, description: $description, category: $category, points: $points, assigneeId: $assigneeId, deadline: $deadline)';
}


}

/// @nodoc
abstract mixin class _$CreateTaskParamsCopyWith<$Res> implements $CreateTaskParamsCopyWith<$Res> {
  factory _$CreateTaskParamsCopyWith(_CreateTaskParams value, $Res Function(_CreateTaskParams) _then) = __$CreateTaskParamsCopyWithImpl;
@override @useResult
$Res call({
 String title, String? description, TaskCategory? category, int? points, String assigneeId, String? deadline
});




}
/// @nodoc
class __$CreateTaskParamsCopyWithImpl<$Res>
    implements _$CreateTaskParamsCopyWith<$Res> {
  __$CreateTaskParamsCopyWithImpl(this._self, this._then);

  final _CreateTaskParams _self;
  final $Res Function(_CreateTaskParams) _then;

/// Create a copy of CreateTaskParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? title = null,Object? description = freezed,Object? category = freezed,Object? points = freezed,Object? assigneeId = null,Object? deadline = freezed,}) {
  return _then(_CreateTaskParams(
title: null == title ? _self.title : title // ignore: cast_nullable_to_non_nullable
as String,description: freezed == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory?,points: freezed == points ? _self.points : points // ignore: cast_nullable_to_non_nullable
as int?,assigneeId: null == assigneeId ? _self.assigneeId : assigneeId // ignore: cast_nullable_to_non_nullable
as String,deadline: freezed == deadline ? _self.deadline : deadline // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$QueryTaskParams {

 int? get page; int? get pageSize; TaskStatus? get status; TaskCategory? get category; String? get role;
/// Create a copy of QueryTaskParams
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$QueryTaskParamsCopyWith<QueryTaskParams> get copyWith => _$QueryTaskParamsCopyWithImpl<QueryTaskParams>(this as QueryTaskParams, _$identity);

  /// Serializes this QueryTaskParams to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is QueryTaskParams&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.status, status) || other.status == status)&&(identical(other.category, category) || other.category == category)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,page,pageSize,status,category,role);

@override
String toString() {
  return 'QueryTaskParams(page: $page, pageSize: $pageSize, status: $status, category: $category, role: $role)';
}


}

/// @nodoc
abstract mixin class $QueryTaskParamsCopyWith<$Res>  {
  factory $QueryTaskParamsCopyWith(QueryTaskParams value, $Res Function(QueryTaskParams) _then) = _$QueryTaskParamsCopyWithImpl;
@useResult
$Res call({
 int? page, int? pageSize, TaskStatus? status, TaskCategory? category, String? role
});




}
/// @nodoc
class _$QueryTaskParamsCopyWithImpl<$Res>
    implements $QueryTaskParamsCopyWith<$Res> {
  _$QueryTaskParamsCopyWithImpl(this._self, this._then);

  final QueryTaskParams _self;
  final $Res Function(QueryTaskParams) _then;

/// Create a copy of QueryTaskParams
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? page = freezed,Object? pageSize = freezed,Object? status = freezed,Object? category = freezed,Object? role = freezed,}) {
  return _then(_self.copyWith(
page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,pageSize: freezed == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}

}


/// Adds pattern-matching-related methods to [QueryTaskParams].
extension QueryTaskParamsPatterns on QueryTaskParams {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _QueryTaskParams value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _QueryTaskParams() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _QueryTaskParams value)  $default,){
final _that = this;
switch (_that) {
case _QueryTaskParams():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _QueryTaskParams value)?  $default,){
final _that = this;
switch (_that) {
case _QueryTaskParams() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int? page,  int? pageSize,  TaskStatus? status,  TaskCategory? category,  String? role)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _QueryTaskParams() when $default != null:
return $default(_that.page,_that.pageSize,_that.status,_that.category,_that.role);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int? page,  int? pageSize,  TaskStatus? status,  TaskCategory? category,  String? role)  $default,) {final _that = this;
switch (_that) {
case _QueryTaskParams():
return $default(_that.page,_that.pageSize,_that.status,_that.category,_that.role);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int? page,  int? pageSize,  TaskStatus? status,  TaskCategory? category,  String? role)?  $default,) {final _that = this;
switch (_that) {
case _QueryTaskParams() when $default != null:
return $default(_that.page,_that.pageSize,_that.status,_that.category,_that.role);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _QueryTaskParams implements QueryTaskParams {
  const _QueryTaskParams({this.page, this.pageSize, this.status, this.category, this.role});
  factory _QueryTaskParams.fromJson(Map<String, dynamic> json) => _$QueryTaskParamsFromJson(json);

@override final  int? page;
@override final  int? pageSize;
@override final  TaskStatus? status;
@override final  TaskCategory? category;
@override final  String? role;

/// Create a copy of QueryTaskParams
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$QueryTaskParamsCopyWith<_QueryTaskParams> get copyWith => __$QueryTaskParamsCopyWithImpl<_QueryTaskParams>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$QueryTaskParamsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _QueryTaskParams&&(identical(other.page, page) || other.page == page)&&(identical(other.pageSize, pageSize) || other.pageSize == pageSize)&&(identical(other.status, status) || other.status == status)&&(identical(other.category, category) || other.category == category)&&(identical(other.role, role) || other.role == role));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,page,pageSize,status,category,role);

@override
String toString() {
  return 'QueryTaskParams(page: $page, pageSize: $pageSize, status: $status, category: $category, role: $role)';
}


}

/// @nodoc
abstract mixin class _$QueryTaskParamsCopyWith<$Res> implements $QueryTaskParamsCopyWith<$Res> {
  factory _$QueryTaskParamsCopyWith(_QueryTaskParams value, $Res Function(_QueryTaskParams) _then) = __$QueryTaskParamsCopyWithImpl;
@override @useResult
$Res call({
 int? page, int? pageSize, TaskStatus? status, TaskCategory? category, String? role
});




}
/// @nodoc
class __$QueryTaskParamsCopyWithImpl<$Res>
    implements _$QueryTaskParamsCopyWith<$Res> {
  __$QueryTaskParamsCopyWithImpl(this._self, this._then);

  final _QueryTaskParams _self;
  final $Res Function(_QueryTaskParams) _then;

/// Create a copy of QueryTaskParams
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? page = freezed,Object? pageSize = freezed,Object? status = freezed,Object? category = freezed,Object? role = freezed,}) {
  return _then(_QueryTaskParams(
page: freezed == page ? _self.page : page // ignore: cast_nullable_to_non_nullable
as int?,pageSize: freezed == pageSize ? _self.pageSize : pageSize // ignore: cast_nullable_to_non_nullable
as int?,status: freezed == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as TaskStatus?,category: freezed == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as TaskCategory?,role: freezed == role ? _self.role : role // ignore: cast_nullable_to_non_nullable
as String?,
  ));
}


}


/// @nodoc
mixin _$TaskStats {

 int get total; int get completed; int get pending; int get inProgress;
/// Create a copy of TaskStats
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TaskStatsCopyWith<TaskStats> get copyWith => _$TaskStatsCopyWithImpl<TaskStats>(this as TaskStats, _$identity);

  /// Serializes this TaskStats to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TaskStats&&(identical(other.total, total) || other.total == total)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.inProgress, inProgress) || other.inProgress == inProgress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,completed,pending,inProgress);

@override
String toString() {
  return 'TaskStats(total: $total, completed: $completed, pending: $pending, inProgress: $inProgress)';
}


}

/// @nodoc
abstract mixin class $TaskStatsCopyWith<$Res>  {
  factory $TaskStatsCopyWith(TaskStats value, $Res Function(TaskStats) _then) = _$TaskStatsCopyWithImpl;
@useResult
$Res call({
 int total, int completed, int pending, int inProgress
});




}
/// @nodoc
class _$TaskStatsCopyWithImpl<$Res>
    implements $TaskStatsCopyWith<$Res> {
  _$TaskStatsCopyWithImpl(this._self, this._then);

  final TaskStats _self;
  final $Res Function(TaskStats) _then;

/// Create a copy of TaskStats
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? total = null,Object? completed = null,Object? pending = null,Object? inProgress = null,}) {
  return _then(_self.copyWith(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,inProgress: null == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TaskStats].
extension TaskStatsPatterns on TaskStats {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TaskStats value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TaskStats() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TaskStats value)  $default,){
final _that = this;
switch (_that) {
case _TaskStats():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TaskStats value)?  $default,){
final _that = this;
switch (_that) {
case _TaskStats() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int total,  int completed,  int pending,  int inProgress)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TaskStats() when $default != null:
return $default(_that.total,_that.completed,_that.pending,_that.inProgress);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int total,  int completed,  int pending,  int inProgress)  $default,) {final _that = this;
switch (_that) {
case _TaskStats():
return $default(_that.total,_that.completed,_that.pending,_that.inProgress);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int total,  int completed,  int pending,  int inProgress)?  $default,) {final _that = this;
switch (_that) {
case _TaskStats() when $default != null:
return $default(_that.total,_that.completed,_that.pending,_that.inProgress);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TaskStats implements TaskStats {
  const _TaskStats({this.total = 0, this.completed = 0, this.pending = 0, this.inProgress = 0});
  factory _TaskStats.fromJson(Map<String, dynamic> json) => _$TaskStatsFromJson(json);

@override@JsonKey() final  int total;
@override@JsonKey() final  int completed;
@override@JsonKey() final  int pending;
@override@JsonKey() final  int inProgress;

/// Create a copy of TaskStats
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TaskStatsCopyWith<_TaskStats> get copyWith => __$TaskStatsCopyWithImpl<_TaskStats>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TaskStatsToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _TaskStats&&(identical(other.total, total) || other.total == total)&&(identical(other.completed, completed) || other.completed == completed)&&(identical(other.pending, pending) || other.pending == pending)&&(identical(other.inProgress, inProgress) || other.inProgress == inProgress));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hash(runtimeType,total,completed,pending,inProgress);

@override
String toString() {
  return 'TaskStats(total: $total, completed: $completed, pending: $pending, inProgress: $inProgress)';
}


}

/// @nodoc
abstract mixin class _$TaskStatsCopyWith<$Res> implements $TaskStatsCopyWith<$Res> {
  factory _$TaskStatsCopyWith(_TaskStats value, $Res Function(_TaskStats) _then) = __$TaskStatsCopyWithImpl;
@override @useResult
$Res call({
 int total, int completed, int pending, int inProgress
});




}
/// @nodoc
class __$TaskStatsCopyWithImpl<$Res>
    implements _$TaskStatsCopyWith<$Res> {
  __$TaskStatsCopyWithImpl(this._self, this._then);

  final _TaskStats _self;
  final $Res Function(_TaskStats) _then;

/// Create a copy of TaskStats
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? total = null,Object? completed = null,Object? pending = null,Object? inProgress = null,}) {
  return _then(_TaskStats(
total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as int,completed: null == completed ? _self.completed : completed // ignore: cast_nullable_to_non_nullable
as int,pending: null == pending ? _self.pending : pending // ignore: cast_nullable_to_non_nullable
as int,inProgress: null == inProgress ? _self.inProgress : inProgress // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}

// dart format on
