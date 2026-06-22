import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models/task.dart';
import '../../providers/couple_provider.dart';
import '../../services/task_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/app_page.dart';
import '../../widgets/page_header.dart';
import '../../widgets/romantic_button.dart';
import '../../widgets/romantic_card.dart';

class TaskCreateScreen extends ConsumerStatefulWidget {
  const TaskCreateScreen({super.key});
  @override
  ConsumerState<TaskCreateScreen> createState() => _TaskCreateScreenState();
}

class _TaskCreateScreenState extends ConsumerState<TaskCreateScreen> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final TaskCategory _category = TaskCategory.custom;
  double _points = 20;
  DateTime? _deadline;
  bool _loading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final value = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 3650)),
    );
    if (value == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: _deadline == null
          ? TimeOfDay.fromDateTime(value)
          : TimeOfDay.fromDateTime(_deadline!),
    );
    if (time == null || !mounted) return;
    final deadline = DateTime(
      value.year,
      value.month,
      value.day,
      time.hour,
      time.minute,
    );
    if (!deadline.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('截止时间必须晚于当前时间')));
      return;
    }
    setState(() => _deadline = deadline);
  }

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请输入任务标题')));
      return;
    }
    if (_deadline != null && !_deadline!.isAfter(DateTime.now())) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('截止时间必须晚于当前时间')));
      return;
    }
    final couple = ref.read(coupleProvider);
    if (couple == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请先绑定另一半')));
      return;
    }
    setState(() => _loading = true);
    try {
      await TaskService().createTask(
        CreateTaskParams(
          title: title,
          description: _descriptionController.text.trim().isEmpty
              ? null
              : _descriptionController.text.trim(),
          category: _category,
          points: _points.round(),
          assigneeId: couple.partnerId,
          deadline: _deadline?.toUtc().toIso8601String(),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('创建成功')));
      Navigator.of(context).pop();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('创建失败: $error')));
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppPage(
      appBar: AppBar(title: const Text('创建任务')),
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      appBarBodyOffset: 12,
      contentAlignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const PageHeader(eyebrow: '设定一个小小的甜蜜挑战', title: '新建任务'),
          const SizedBox(height: 20),
          RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('任务名称', style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('task-title-field'),
                  controller: _titleController,
                  maxLength: 100,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(hintText: '想让 TA 完成什么？'),
                ),
              ],
            ),
          ),
          RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('任务说明', style: theme.textTheme.bodySmall),
                const SizedBox(height: 8),
                TextField(
                  key: const ValueKey('task-description-field'),
                  controller: _descriptionController,
                  maxLength: 120,
                  maxLines: 4,
                  decoration: const InputDecoration(
                    hintText: '写清楚完成条件，TA 会更容易行动。',
                  ),
                ),
              ],
            ),
          ),
          RomanticCard(
            margin: const EdgeInsets.only(bottom: 14),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: AppColors.honeySoft,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: AppColors.honeyDeep.withValues(alpha: 0.12),
                        ),
                      ),
                      child: const Icon(
                        Icons.stars_rounded,
                        color: AppColors.honeyDeep,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('奖励积分', style: theme.textTheme.titleMedium),
                          Text(
                            '建议 10 到 50 分',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${_points.round()}',
                      style: theme.textTheme.displayLarge,
                    ),
                  ],
                ),
                Slider(
                  value: _points,
                  min: 1,
                  max: 100,
                  divisions: 99,
                  onChanged: (value) => setState(() => _points = value),
                ),
              ],
            ),
          ),
          RomanticCard(
            key: const ValueKey('task-deadline-control'),
            margin: const EdgeInsets.only(bottom: 24),
            onTap: _pickDeadline,
            child: Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.skySoft,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(
                      color: AppColors.skyDeep.withValues(alpha: 0.12),
                    ),
                  ),
                  child: const Icon(
                    Icons.calendar_month_rounded,
                    color: AppColors.skyDeep,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('截止时间', style: theme.textTheme.titleMedium),
                      Text(
                        _deadline == null
                            ? '不设置截止时间'
                            : '${_deadline!.year}/${_deadline!.month}/${_deadline!.day} '
                                  '${_deadline!.hour.toString().padLeft(2, '0')}:'
                                  '${_deadline!.minute.toString().padLeft(2, '0')}',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right_rounded, color: AppColors.muted),
              ],
            ),
          ),
          RomanticButton.primary(
            label: '保存任务',
            onPressed: _loading ? null : _submit,
            loading: _loading,
          ),
        ],
      ),
    );
  }
}
