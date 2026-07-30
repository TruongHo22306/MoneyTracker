import 'package:flutter/material.dart';

import '../../../core/utils/money_formatter.dart';
import '../models/saving_goal.dart';

class SavingGoalCard extends StatelessWidget {
  final SavingGoal savingGoal;
  final VoidCallback onUpdateProgress;
  final VoidCallback onDelete;

  const SavingGoalCard({
    super.key,
    required this.savingGoal,
    required this.onUpdateProgress,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final progressPercent = (savingGoal.progress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(context),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: savingGoal.progress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$progressPercent%'),
                Text(
                  '${MoneyFormatter.formatVnd(savingGoal.currentAmount)} / ${MoneyFormatter.formatVnd(savingGoal.targetAmount)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Còn thiếu: ${MoneyFormatter.formatVnd(savingGoal.remainingAmount)}',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (savingGoal.deadline != null) ...[
              const SizedBox(height: 4),
              Text(
                'Deadline: ${MoneyFormatter.formatDate(savingGoal.deadline!)}',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: savingGoal.isCompleted ? null : onUpdateProgress,
                    icon: const Icon(Icons.edit_outlined),
                    label: const Text('Cập nhật'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: onDelete,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildHeader(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            savingGoal.name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        buildStatusChip(context),
      ],
    );
  }

  Widget buildStatusChip(BuildContext context) {
    String label;
    IconData icon;

    switch (savingGoal.status) {
      case SavingGoalStatuses.completed:
        label = 'Hoàn thành';
        icon = Icons.check_circle_outline;
        break;
      case SavingGoalStatuses.cancelled:
        label = 'Đã hủy';
        icon = Icons.cancel_outlined;
        break;
      case SavingGoalStatuses.active:
      default:
        label = 'Đang tiết kiệm';
        icon = Icons.savings_outlined;
        break;
    }

    return Chip(avatar: Icon(icon, size: 18), label: Text(label));
  }
}
