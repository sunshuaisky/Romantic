import 'package:freezed_annotation/freezed_annotation.dart';

part 'task.freezed.dart';
part 'task.g.dart';

enum TaskStatus {
  pending,
  accepted,
  @JsonValue('in_progress')
  inProgress,
  completed,
  confirmed,
  rejected,
  cancelled,
}

enum TaskCategory { housework, romance, health, learning, custom }

@freezed
abstract class Task with _$Task {
  const factory Task({
    required String id,
    required String coupleId,
    required String creatorId,
    required String assigneeId,
    required String title,
    String? description,
    @Default(TaskCategory.custom) TaskCategory category,
    @Default(0) int points,
    @Default(TaskStatus.pending) TaskStatus status,
    String? deadline,
    String? completedAt,
    String? confirmedAt,
    String? rejectReason,
    required String createdAt,
    required String updatedAt,
  }) = _Task;

  factory Task.fromJson(Map<String, dynamic> json) => _$TaskFromJson(json);
}

@freezed
abstract class CreateTaskParams with _$CreateTaskParams {
  const factory CreateTaskParams({
    required String title,
    String? description,
    TaskCategory? category,
    int? points,
    required String assigneeId,
    String? deadline,
  }) = _CreateTaskParams;

  factory CreateTaskParams.fromJson(Map<String, dynamic> json) =>
      _$CreateTaskParamsFromJson(json);
}

@freezed
abstract class QueryTaskParams with _$QueryTaskParams {
  const factory QueryTaskParams({
    int? page,
    int? pageSize,
    TaskStatus? status,
    TaskCategory? category,
    String? role,
  }) = _QueryTaskParams;

  factory QueryTaskParams.fromJson(Map<String, dynamic> json) =>
      _$QueryTaskParamsFromJson(json);
}

@freezed
abstract class TaskStats with _$TaskStats {
  const factory TaskStats({
    @Default(0) int total,
    @Default(0) int completed,
    @Default(0) int pending,
    @Default(0) int inProgress,
  }) = _TaskStats;

  factory TaskStats.fromJson(Map<String, dynamic> json) =>
      _$TaskStatsFromJson(json);
}
