import '../core/network/api_client.dart';
import '../models/task.dart';
import '../models/page_result.dart';

class TaskService {
  final ApiClient _client = ApiClient.instance;

  /// 创建任务
  Future<Task> createTask(CreateTaskParams params) async {
    final data = params.toJson()..removeWhere((_, v) => v == null);
    return _client.post<Task>(
      '/task',
      data: data,
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 获取任务列表
  Future<PageResult<Task>> getTaskList({QueryTaskParams? query}) async {
    final params = query?.toJson()?..removeWhere((_, v) => v == null);
    return _client.get<PageResult<Task>>(
      '/task',
      queryParameters: params,
      fromJson: (json) => PageResult<Task>.fromJson(
        json as Map<String, dynamic>,
        (obj) => Task.fromJson(obj as Map<String, dynamic>),
      ),
    );
  }

  /// 获取任务详情
  Future<Task> getTaskDetail(String id) async {
    return _client.get<Task>(
      '/task/$id',
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 获取任务统计
  Future<TaskStats> getTaskStats() async {
    return _client.get<TaskStats>(
      '/task/stats',
      fromJson: (json) => TaskStats.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 接受任务
  Future<Task> acceptTask(String id) async {
    return _client.patch<Task>(
      '/task/$id/accept',
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 开始任务
  Future<Task> startTask(String id) async {
    return _client.patch<Task>(
      '/task/$id/start',
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 完成任务
  Future<Task> completeTask(String id) async {
    return _client.patch<Task>(
      '/task/$id/complete',
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 确认任务
  Future<Task> confirmTask(String id) async {
    return _client.patch<Task>(
      '/task/$id/confirm',
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 拒绝任务
  Future<Task> rejectTask(String id, {String? reason}) async {
    return _client.patch<Task>(
      '/task/$id/reject',
      data: reason != null ? {'reason': reason} : null,
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }

  /// 取消任务
  Future<Task> cancelTask(String id) async {
    return _client.patch<Task>(
      '/task/$id/cancel',
      fromJson: (json) => Task.fromJson(json as Map<String, dynamic>),
    );
  }
}
