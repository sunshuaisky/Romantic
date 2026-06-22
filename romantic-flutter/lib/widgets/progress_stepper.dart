import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class ProgressStepper extends StatelessWidget {
  final int currentStep;
  final List<String> labels;
  const ProgressStepper({
    super.key,
    required this.currentStep,
    this.labels = const ['发布', '接受', '进行', '完成', '确认'],
  });

  @override
  Widget build(BuildContext context) {
    final step = labels.isEmpty ? 0 : currentStep.clamp(0, labels.length - 1);
    return Semantics(
      label: '任务进度 ${labels.isEmpty ? 0 : step + 1}/${labels.length}',
      child: Row(
        children: [
          for (var index = 0; index < labels.length; index++) ...[
            Expanded(
              child: _Step(label: labels[index], state: _state(index, step)),
            ),
            if (index < labels.length - 1)
              Expanded(
                child: Container(
                  height: 3,
                  color: index < step ? AppColors.strawberry : AppColors.line,
                ),
              ),
          ],
        ],
      ),
    );
  }

  _StepState _state(int index, int step) {
    if (index < step) return _StepState.done;
    if (index == step) return _StepState.current;
    return _StepState.future;
  }
}

enum _StepState { done, current, future }

class _Step extends StatelessWidget {
  final String label;
  final _StepState state;
  const _Step({required this.label, required this.state});
  @override
  Widget build(BuildContext context) {
    final active = state != _StepState.future;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: active ? AppColors.primaryGradient : null,
            color: active ? null : AppColors.cream2,
            border: Border.all(
              color: active ? AppColors.strawberryDeep : AppColors.line2,
            ),
          ),
          child: Icon(
            state == _StepState.done
                ? Icons.check_rounded
                : Icons.favorite_rounded,
            size: 16,
            color: active ? AppColors.cream0 : AppColors.muted,
          ),
        ),
        const SizedBox(height: 6),
        FittedBox(
          child: Text(
            label,
            style: TextStyle(
              color: active ? AppColors.strawberryDeep : AppColors.muted,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
