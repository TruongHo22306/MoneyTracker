import 'package:flutter/material.dart';

import '../../../core/utils/money_formatter.dart';
import '../models/debt.dart';

class DebtCard extends StatelessWidget {
  final Debt debt;
  final VoidCallback onAddPayment;
  final VoidCallback onDelete;

  const DebtCard({
    super.key,
    required this.debt,
    required this.onAddPayment,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final progressPercent = (debt.paymentProgress * 100).round();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(context),
            const SizedBox(height: 8),
            Text(
              debt.isLend ? 'Người khác nợ mình' : 'Mình nợ người khác',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: debt.paymentProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Đã thanh toán: $progressPercent%'),
                Text(
                  '${MoneyFormatter.formatVnd(debt.paidAmount)} / ${MoneyFormatter.formatVnd(debt.amount)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Còn lại: ${MoneyFormatter.formatVnd(debt.remainingAmount)}',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            if (debt.dueDate != null) ...[
              const SizedBox(height: 4),
              Text('Ngày hẹn trả: ${MoneyFormatter.formatDate(debt.dueDate!)}'),
            ],
            if (debt.note.trim().isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Ghi chú: ${debt.note}'),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: debt.isPaid ? null : onAddPayment,
                    icon: const Icon(Icons.payments_outlined),
                    label: Text(debt.isLend ? 'Đã nhận tiền' : 'Đã trả tiền'),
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
        CircleAvatar(
          child: Icon(
            debt.isLend
                ? Icons.call_received_outlined
                : Icons.call_made_outlined,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            debt.personName,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
        ),
        buildStatusChip(),
      ],
    );
  }

  Widget buildStatusChip() {
    String label;
    IconData icon;

    switch (debt.status) {
      case DebtStatuses.paid:
        label = 'Đã xong';
        icon = Icons.check_circle_outline;
        break;
      case DebtStatuses.partial:
        label = 'Một phần';
        icon = Icons.timelapse_outlined;
        break;
      case DebtStatuses.unpaid:
      default:
        label = 'Chưa trả';
        icon = Icons.pending_outlined;
        break;
    }

    return Chip(avatar: Icon(icon, size: 18), label: Text(label));
  }
}
