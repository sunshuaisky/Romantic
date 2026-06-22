import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../providers/user_provider.dart';
import '../../services/task_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/content_state.dart';
import '../../widgets/progress_stepper.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';
import '../../widgets/status_badge.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final String taskId;
  const TaskDetailScreen({super.key, required this.taskId});
  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  final _service = TaskService();
  Task? _task;
  Object? _error;
  bool _loading = true;
  bool _acting = false;
  int _requestId = 0;

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    final requestId = ++_requestId;
    if (mounted) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final task = await _service.getTaskDetail(widget.taskId);
      if (!mounted || requestId != _requestId) return;
      setState(() => _task = task);
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() => _error = error);
    } finally {
      if (mounted && requestId == _requestId) setState(() => _loading = false);
    }
  }

  Future<void> _act(String action) async {
    if (_task == null || _acting) return;
    String? reason;
    if (action == 'reject') {
      reason = await _rejectReason();
      if (reason == null || !mounted) return;
    }
    if (_acting) return;
    setState(() => _acting = true);
    try {
      final updated = switch (action) {
        'accept' => await _service.acceptTask(_task!.id),
        'start' => await _service.startTask(_task!.id),
        'complete' => await _service.completeTask(_task!.id),
        'confirm' => await _service.confirmTask(_task!.id),
        'cancel' => await _service.cancelTask(_task!.id),
        'reject' => await _service.rejectTask(_task!.id, reason: reason),
        _ => _task!,
      };
      if (!mounted) return;
      setState(() => _task = updated);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('操作成功')));
      await _fetch();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('操作失败: $error')));
      }
    } finally {
      if (mounted) setState(() => _acting = false);
    }
  }

  Future<String?> _rejectReason() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('拒绝任务'),
        content: TextField(
          controller: controller,
          maxLength: 200,
          maxLines: 3,
          decoration: const InputDecoration(hintText: '请填写拒绝原因...'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('取消'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.dangerDeep),
            onPressed: () {
              final reason = controller.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('请填写拒绝原因')));
                return;
              }
              Navigator.pop(dialogContext, reason);
            },
            child: const Text('确认拒绝'),
          ),
        ],
      ),
    );
    return result;
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      appBar: AppBar(title: const Text('任务详情')),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      child: _loading && _task == null
          ? ContentState.loading(message: '正在加载任务详情')
          : _error != null && _task == null
          ? ContentState.error(message: '任务详情暂时无法加载', onRetry: _fetch)
          : _task == null
          ? ContentState.error(message: '任务不存在', onRetry: _fetch)
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: RomanticCard(
                      margin: EdgeInsets.zero,
                      elevated: false,
                      child: Row(
                        children: [
                          const Expanded(child: Text('任务状态刷新失败')),
                          RomanticButton.secondary(
                            label: '重试刷新',
                            onPressed: _loading ? null : _fetch,
                            loading: _loading,
                            expanded: false,
                          ),
                        ],
                      ),
                    ),
                  ),
                _DetailContent(
                  task: _task!,
                  userId: ref.watch(userProvider)?.id,
                  acting: _acting || _error != null,
                  onAction: _act,
                ),
              ],
            ),
    );
  }
}

class _DetailContent extends StatelessWidget {
  final Task task;
  final String? userId;
  final bool acting;
  final ValueChanged<String> onAction;
  const _DetailContent({
    required this.task,
    required this.userId,
    required this.acting,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actions = _detailActions(task, userId);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          key: const ValueKey('task-detail-info-card'),
          width: double.infinity,
          child: RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge.taskStatus(_statusName(task.status)),
                const SizedBox(height: 20),
                Text(
                  task.title,
                  style: theme.textTheme.headlineLarge?.copyWith(fontSize: 26),
                ),
                if (task.description?.isNotEmpty ?? false) ...[
                  const SizedBox(height: 12),
                  Text(task.description!, style: theme.textTheme.bodyLarge),
                ],
                const SizedBox(height: 18),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    _InfoChip(
                      icon: Icons.stars_rounded,
                      text: '+${task.points} 积分',
                      background: AppColors.honeySoft,
                      foreground: AppColors.honeyDeep,
                    ),
                    if (task.deadline != null)
                      _InfoChip(
                        icon: Icons.calendar_month_rounded,
                        text: '截止时间 ${_date(task.deadline!)}',
                        background: AppColors.skySoft,
                        foreground: AppColors.skyDeep,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SizedBox(
          key: const ValueKey('task-detail-creator-card'),
          width: double.infinity,
          child: RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.strawberrySoft,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: AppColors.strawberry.withValues(alpha: 0.12),
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: AppColors.strawberry,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('发布人', style: theme.textTheme.titleMedium),
                      Text(
                        task.creatorId == userId
                            ? '我 · ${_date(task.createdAt)}'
                            : 'TA · ${_date(task.createdAt)}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (task.status != TaskStatus.rejected &&
            task.status != TaskStatus.cancelled)
          RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('任务进度', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 18),
                ProgressStepper(currentStep: _progress(task.status)),
              ],
            ),
          ),
        RomanticCard(
          margin: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('完成凭证', style: theme.textTheme.headlineMedium),
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cream1,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Text(
                  '添加文字或图片说明',
                  style: TextStyle(color: AppColors.muted),
                ),
              ),
            ],
          ),
        ),
        if (task.rejectReason?.isNotEmpty ?? false)
          Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: RomanticCard(
              margin: EdgeInsets.zero,
              child: Text(
                '拒绝原因：${task.rejectReason}',
                style: const TextStyle(color: AppColors.dangerDeep),
              ),
            ),
          ),
        for (var index = 0; index < actions.length; index++) ...[
          if (index > 0) const SizedBox(height: 12),
          actions[index].$3
              ? RomanticButton.primary(
                  label: actions[index].$1,
                  onPressed: acting ? null : () => onAction(actions[index].$2),
                )
              : RomanticButton.primary(
                  label: actions[index].$1,
                  onPressed: acting ? null : () => onAction(actions[index].$2),
                  loading: acting,
                ),
        ],
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;
  const _InfoChip({
    required this.icon,
    required this.text,
    required this.background,
    required this.foreground,
  });
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(15),
      border: Border.all(color: foreground.withValues(alpha: .18)),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: foreground),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: foreground,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    ),
  );
}

List<(String, String, bool)> _detailActions(Task task, String? userId) {
  final actions = <(String, String, bool)>[];
  final assignee = task.assigneeId == userId;
  final creator = task.creatorId == userId;
  if (assignee && task.status == TaskStatus.pending) {
    actions.addAll([('接受任务', 'accept', false), ('拒绝', 'reject', true)]);
  }
  if (assignee && task.status == TaskStatus.rejected) {
    actions.add(('重新接受', 'accept', false));
  }
  if (assignee && task.status == TaskStatus.accepted) {
    actions.add(('开始执行', 'start', false));
  }
  if (assignee && task.status == TaskStatus.inProgress) {
    actions.add(('标记完成', 'complete', false));
  }
  if (creator && task.status == TaskStatus.completed) {
    actions.addAll([('确认完成', 'confirm', false), ('拒绝', 'reject', true)]);
  }
  if (_canCancel(task, userId)) {
    actions.add(('取消任务', 'cancel', true));
  }
  return actions;
}

bool _canCancel(Task task, String? userId) =>
    task.creatorId == userId &&
    {
      TaskStatus.pending,
      TaskStatus.accepted,
      TaskStatus.inProgress,
    }.contains(task.status);

int _progress(TaskStatus status) => switch (status) {
  TaskStatus.pending => 0,
  TaskStatus.accepted => 1,
  TaskStatus.inProgress => 2,
  TaskStatus.completed => 3,
  TaskStatus.confirmed => 4,
  _ => 0,
};

String _statusName(TaskStatus status) =>
    status == TaskStatus.inProgress ? 'in_progress' : status.name;

String _date(String value) {
  final date = DateTime.tryParse(value)?.toLocal();
  return date == null
      ? value
      : '${date.year}/${date.month}/${date.day} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
