// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'task.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Task _$TaskFromJson(Map<String, dynamic> json) => _Task(
  id: json['id'] as String,
  coupleId: json['coupleId'] as String,
  creatorId: json['creatorId'] as String,
  assigneeId: json['assigneeId'] as String,
  title: json['title'] as String,
  description: json['description'] as String?,
  category:
      $enumDecodeNullable(_$TaskCategoryEnumMap, json['category']) ??
      TaskCategory.custom,
  points: (json['points'] as num?)?.toInt() ?? 0,
  status:
      $enumDecodeNullable(_$TaskStatusEnumMap, json['status']) ??
      TaskStatus.pending,
  deadline: json['deadline'] as String?,
  completedAt: json['completedAt'] as String?,
  confirmedAt: json['confirmedAt'] as String?,
  rejectReason: json['rejectReason'] as String?,
  createdAt: json['createdAt'] as String,
  updatedAt: json['updatedAt'] as String,
);

Map<String, dynamic> _$TaskToJson(_Task instance) => <String, dynamic>{
  'id': instance.id,
  'coupleId': instance.coupleId,
  'creatorId': instance.creatorId,
  'assigneeId': instance.assigneeId,
  'title': instance.title,
  'description': instance.description,
  'category': _$TaskCategoryEnumMap[instance.category]!,
  'points': instance.points,
  'status': _$TaskStatusEnumMap[instance.status]!,
  'deadline': instance.deadline,
  'completedAt': instance.completedAt,
  'confirmedAt': instance.confirmedAt,
  'rejectReason': instance.rejectReason,
  'createdAt': instance.createdAt,
  'updatedAt': instance.updatedAt,
};

const _$TaskCategoryEnumMap = {
  TaskCategory.housework: 'housework',
  TaskCategory.romance: 'romance',
  TaskCategory.health: 'health',
  TaskCategory.learning: 'learning',
  TaskCategory.custom: 'custom',
};

const _$TaskStatusEnumMap = {
  TaskStatus.pending: 'pending',
  TaskStatus.accepted: 'accepted',
  TaskStatus.inProgress: 'in_progress',
  TaskStatus.completed: 'completed',
  TaskStatus.confirmed: 'confirmed',
  TaskStatus.rejected: 'rejected',
  TaskStatus.cancelled: 'cancelled',
};

_CreateTaskParams _$CreateTaskParamsFromJson(Map<String, dynamic> json) =>
    _CreateTaskParams(
      title: json['title'] as String,
      description: json['description'] as String?,
      category: $enumDecodeNullable(_$TaskCategoryEnumMap, json['category']),
      points: (json['points'] as num?)?.toInt(),
      assigneeId: json['assigneeId'] as String,
      deadline: json['deadline'] as String?,
    );

Map<String, dynamic> _$CreateTaskParamsToJson(_CreateTaskParams instance) =>
    <String, dynamic>{
      'title': instance.title,
      'description': instance.description,
      'category': _$TaskCategoryEnumMap[instance.category],
      'points': instance.points,
      'assigneeId': instance.assigneeId,
      'deadline': instance.deadline,
    };

_QueryTaskParams _$QueryTaskParamsFromJson(Map<String, dynamic> json) =>
    _QueryTaskParams(
      page: (json['page'] as num?)?.toInt(),
      pageSize: (json['pageSize'] as num?)?.toInt(),
      status: $enumDecodeNullable(_$TaskStatusEnumMap, json['status']),
      category: $enumDecodeNullable(_$TaskCategoryEnumMap, json['category']),
      role: json['role'] as String?,
    );

Map<String, dynamic> _$QueryTaskParamsToJson(_QueryTaskParams instance) =>
    <String, dynamic>{
      'page': instance.page,
      'pageSize': instance.pageSize,
      'status': _$TaskStatusEnumMap[instance.status],
      'category': _$TaskCategoryEnumMap[instance.category],
      'role': instance.role,
    };

_TaskStats _$TaskStatsFromJson(Map<String, dynamic> json) => _TaskStats(
  total: (json['total'] as num?)?.toInt() ?? 0,
  completed: (json['completed'] as num?)?.toInt() ?? 0,
  pending: (json['pending'] as num?)?.toInt() ?? 0,
  inProgress: (json['inProgress'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$TaskStatsToJson(_TaskStats instance) =>
    <String, dynamic>{
      'total': instance.total,
      'completed': instance.completed,
      'pending': instance.pending,
      'inProgress': instance.inProgress,
    };
