import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../models/task.dart';
import '../../providers/couple_provider.dart';
import '../../providers/user_provider.dart';
import '../../services/task_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/content_state.dart';
import '../../widgets/empty_state.dart';
import '../../widgets/gradient_fab.dart';
import '../../widgets/page_header.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';
import '../../widgets/status_badge.dart';

class TaskScreen extends ConsumerStatefulWidget {
  const TaskScreen({super.key});

  @override
  ConsumerState<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends ConsumerState<TaskScreen> {
  final _service = TaskService();
  _TaskTab _tab = _TaskTab.active;
  List<Task> _tasks = const [];
  Object? _error;
  Object? _loadMoreError;
  bool _loading = true;
  bool _loadingMore = false;
  int _requestId = 0;
  final Map<TaskStatus, int> _nextPages = {};
  final Set<TaskStatus> _exhaustedStatuses = {};
  final Set<String> _actingTaskIds = {};

  @override
  void initState() {
    super.initState();
    _fetchTasks();
  }

  Future<void> _fetchTasks({bool loadMore = false}) async {
    if (ref.read(coupleProvider) == null) {
      if (mounted) {
        setState(() {
          _loading = false;
          _tasks = const [];
          _error = null;
        });
      }
      return;
    }
    if (loadMore && (_loading || _loadingMore)) return;
    final requestId = ++_requestId;
    if (mounted) {
      setState(() {
        if (loadMore) {
          _loadingMore = true;
          _loadMoreError = null;
        } else {
          _loading = true;
          _tasks = const [];
          _nextPages.clear();
          _exhaustedStatuses.clear();
          _loadMoreError = null;
        }
        _error = null;
      });
    }
    try {
      final statuses = loadMore
          ? _tab.statuses
                .where((status) => !_exhaustedStatuses.contains(status))
                .toList()
          : _tab.statuses;
      final results = await Future.wait(
        statuses.map(
          (status) => _service.getTaskList(
            query: QueryTaskParams(
              page: loadMore ? (_nextPages[status] ?? 2) : 1,
              pageSize: 20,
              status: status,
            ),
          ),
        ),
      );
      if (!mounted || requestId != _requestId) return;
      final byId = <String, Task>{
        if (loadMore)
          for (final task in _tasks) task.id: task,
      };
      for (var index = 0; index < results.length; index++) {
        final result = results[index];
        final status = statuses[index];
        for (final task in result.list) {
          byId.putIfAbsent(task.id, () => task);
        }
        final pageSize = result.pageSize > 0 ? result.pageSize : 20;
        if (result.page * pageSize >= result.total) {
          _exhaustedStatuses.add(status);
        } else {
          _nextPages[status] = result.page + 1;
        }
      }
      setState(() => _tasks = byId.values.toList());
    } catch (error) {
      if (!mounted || requestId != _requestId) return;
      setState(() {
        if (loadMore) {
          _loadMoreError = error;
        } else {
          _error = error;
        }
      });
    } finally {
      if (mounted && requestId == _requestId) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _handleAction(Task task, String action) async {
    if (_actingTaskIds.contains(task.id)) return;
    String? reason;
    if (action == 'reject') {
      reason = await _showRejectDialog();
      if (reason == null || !mounted) return;
    }
    if (_actingTaskIds.contains(task.id)) return;
    setState(() => _actingTaskIds.add(task.id));
    try {
      final updated = switch (action) {
        'accept' => await _service.acceptTask(task.id),
        'start' => await _service.startTask(task.id),
        'complete' => await _service.completeTask(task.id),
        'confirm' => await _service.confirmTask(task.id),
        'cancel' => await _service.cancelTask(task.id),
        'reject' => await _service.rejectTask(task.id, reason: reason),
        _ => task,
      };
      if (!mounted) return;
      setState(
        () => _tasks = [
          for (final item in _tasks)
            if (item.id == updated.id) updated else item,
        ],
      );
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('操作成功')));
      await _fetchTasks();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('操作失败: $error')));
      }
    } finally {
      if (mounted) setState(() => _actingTaskIds.remove(task.id));
    }
  }

  Future<String?> _showRejectDialog() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('拒绝任务'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          maxLength: 200,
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
              final value = controller.text.trim();
              if (value.isEmpty) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(const SnackBar(content: Text('请填写拒绝原因')));
                return;
              }
              Navigator.pop(dialogContext, value);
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
    final theme = Theme.of(context);
    ref.listen(coupleProvider, (previous, next) {
      if (previous == null && next != null) {
        _fetchTasks();
      } else if (previous != null && next == null) {
        _requestId++;
        setState(() {
          _tasks = const [];
          _error = null;
          _loadMoreError = null;
          _loading = false;
          _loadingMore = false;
        });
      }
    });
    final couple = ref.watch(coupleProvider);
    final userId = ref.watch(userProvider)?.id;
    if (couple == null) {
      return AppPage(
        child: EmptyState(
          icon: Icons.favorite_rounded,
          title: '还没有绑定另一半',
          subtitle: '绑定后可一起完成任务赚积分',
          action: RomanticButton.primary(
            label: '去绑定',
            onPressed: () => context.push('/couple/bind'),
            expanded: false,
          ),
        ),
      );
    }

    return AppPage.scrollableBody(
      onRefresh: _fetchTasks,
      shellBottomPadding: 120,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      floatingActionButton: GradientFab(
        key: const ValueKey('task-create-fab'),
        semanticLabel: '新建任务',
        onPressed: () =>
            context.push('/task/create').then((_) => _fetchTasks()),
      ),
      bodyBuilder: (context, padding) => ListView(
        key: const ValueKey('task-list-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: padding,
        children: [
          PageHeader(
            eyebrow: '把爱变成可完成的小事',
            title: '任务中心',
            titleStyle: theme.textTheme.headlineLarge?.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 18),
          _StatusFilter(
            tab: _tab,
            onChanged: (value) {
              if (value == _tab) return;
              _requestId++;
              setState(() {
                _tab = value;
                _tasks = const [];
                _error = null;
                _loadMoreError = null;
                _loading = true;
                _loadingMore = false;
              });
              _fetchTasks();
            },
          ),
          const SizedBox(height: 20),
          if (_loading)
            ContentState.loading(message: '正在加载任务')
          else if (_error != null)
            ContentState.error(message: '任务列表暂时无法加载', onRetry: _fetchTasks)
          else if (_tasks.isEmpty)
            EmptyState(
              icon: Icons.assignment_rounded,
              title: '暂无任务',
              subtitle: '新建一件想和 TA 一起完成的小事',
            )
          else
            for (final task in _tasks)
              _TaskCard(
                task: task,
                userId: userId,
                onTap: () =>
                    context.push('/task/${task.id}').then((_) => _fetchTasks()),
                onAction: (action) => _handleAction(task, action),
                acting: _actingTaskIds.contains(task.id),
              ),
          if (_loadMoreError != null && _tasks.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: RomanticCard(
                margin: EdgeInsets.zero,
                elevated: false,
                child: Row(
                  children: [
                    const Expanded(child: Text('加载更多失败')),
                    RomanticButton.secondary(
                      label: '重试加载',
                      onPressed: _loadingMore
                          ? null
                          : () => _fetchTasks(loadMore: true),
                      loading: _loadingMore,
                      expanded: false,
                    ),
                  ],
                ),
              ),
            )
          else if (!_loading &&
              _error == null &&
              _tasks.isNotEmpty &&
              _exhaustedStatuses.length < _tab.statuses.length)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: RomanticButton.secondary(
                label: '加载更多',
                onPressed: _loadingMore
                    ? null
                    : () => _fetchTasks(loadMore: true),
                loading: _loadingMore,
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusFilter extends StatelessWidget {
  final _TaskTab tab;
  final ValueChanged<_TaskTab> onChanged;
  const _StatusFilter({required this.tab, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return RomanticCard(
      key: const ValueKey('task-status-segmented-filter'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          for (final item in _TaskTab.values)
            Expanded(
              child: Semantics(
                selected: tab == item,
                button: true,
                child: InkWell(
                  onTap: () => onChanged(item),
                  borderRadius: BorderRadius.circular(21),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    constraints: const BoxConstraints(minHeight: 42),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      gradient: tab == item ? AppColors.primaryGradient : null,
                      borderRadius: BorderRadius.circular(21),
                    ),
                    child: Text(
                      item.label,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                        color: tab == item ? AppColors.cream0 : AppColors.muted,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final Task task;
  final String? userId;
  final VoidCallback onTap;
  final ValueChanged<String> onAction;
  final bool acting;
  const _TaskCard({
    required this.task,
    required this.userId,
    required this.onTap,
    required this.onAction,
    required this.acting,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actions = _actionsFor(task, userId);
    final deadline = task.deadline == null ? null : _shortDate(task.deadline!);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: RomanticCard(
        margin: EdgeInsets.zero,
        onTap: acting ? null : onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _TaskIcon(category: task.category, status: task.status),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        task.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        _subtitle(task, userId, deadline),
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                StatusBadge.taskStatus(_statusName(task.status)),
                if (task.points > 0) StatusBadge.points('+${task.points} 积分'),
              ],
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                key: ValueKey('task-action-row-${task.id}'),
                children: [
                  for (var index = 0; index < actions.length; index++) ...[
                    if (index > 0) const SizedBox(width: 8),
                    Expanded(
                      child: RomanticButton.primary(
                        label: actions[index].$1,
                        onPressed: acting
                            ? null
                            : () => onAction(actions[index].$2),
                        loading: acting && !actions[index].$3,
                        compact: true,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TaskIcon extends StatelessWidget {
  final TaskCategory category;
  final TaskStatus status;
  const _TaskIcon({required this.category, required this.status});

  @override
  Widget build(BuildContext context) {
    final colors = _iconColors(status);
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: colors.$1,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: colors.$2.withValues(alpha: 0.12)),
      ),
      child: Icon(_categoryIcon(category), color: colors.$2),
    );
  }

  (Color, Color) _iconColors(TaskStatus status) => switch (status) {
    TaskStatus.completed => (AppColors.mintSoft, AppColors.mintDeep),
    TaskStatus.confirmed => (AppColors.mintSoft, AppColors.mintDeep),
    TaskStatus.rejected => (AppColors.dangerSoft, AppColors.dangerDeep),
    TaskStatus.cancelled => (AppColors.cream2, AppColors.muted),
    _ => (AppColors.strawberrySoft, AppColors.strawberry),
  };
}

List<(String, String, bool)> _actionsFor(Task task, String? userId) {
  final actions = <(String, String, bool)>[];
  final assignee = task.assigneeId == userId;
  final creator = task.creatorId == userId;
  if (assignee && task.status == TaskStatus.pending) {
    actions.addAll([('接受', 'accept', false), ('拒绝', 'reject', true)]);
  }
  if (assignee && task.status == TaskStatus.rejected) {
    actions.add(('重新接受', 'accept', false));
  }
  if (assignee && task.status == TaskStatus.accepted) {
    actions.add(('开始', 'start', false));
  }
  if (assignee && task.status == TaskStatus.inProgress) {
    actions.add(('完成', 'complete', false));
  }
  if (creator && task.status == TaskStatus.completed) {
    actions.addAll([('确认', 'confirm', false), ('拒绝', 'reject', true)]);
  }
  if (creator &&
      {
        TaskStatus.pending,
        TaskStatus.accepted,
        TaskStatus.inProgress,
      }.contains(task.status)) {
    actions.add(('取消', 'cancel', true));
  }
  return actions;
}

String _subtitle(Task task, String? userId, String? deadline) {
  if (task.status == TaskStatus.completed) return '完成后请 TA 确认';
  if (task.status == TaskStatus.confirmed) {
    return '${_shortDate(task.updatedAt)} 已完成';
  }
  if (task.status == TaskStatus.rejected) return '任务已拒绝';
  if (task.status == TaskStatus.cancelled) return '任务已取消';
  final publisher = task.creatorId == userId ? '我发布' : 'TA 发布';
  return deadline == null ? publisher : '截止 $deadline · $publisher';
}

enum _TaskTab {
  active('待完成', [
    TaskStatus.pending,
    TaskStatus.accepted,
    TaskStatus.inProgress,
  ]),
  awaiting('待确认', [TaskStatus.completed]),
  history('已完成', [
    TaskStatus.confirmed,
    TaskStatus.rejected,
    TaskStatus.cancelled,
  ]);

  final String label;
  final List<TaskStatus> statuses;
  const _TaskTab(this.label, this.statuses);
}

String _statusName(TaskStatus status) =>
    status == TaskStatus.inProgress ? 'in_progress' : status.name;

IconData _categoryIcon(TaskCategory category) => switch (category) {
  TaskCategory.housework => Icons.home_rounded,
  TaskCategory.romance => Icons.favorite_rounded,
  TaskCategory.health => Icons.fitness_center_rounded,
  TaskCategory.learning => Icons.auto_stories_rounded,
  TaskCategory.custom => Icons.star_rounded,
};

String _shortDate(String value) {
  final date = DateTime.tryParse(value)?.toLocal();
  return date == null
      ? value
      : '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
}
