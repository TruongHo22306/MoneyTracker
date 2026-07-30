import 'package:flutter/material.dart';

import '../../../core/utils/money_formatter.dart';
import '../../transactions/models/transaction_category_summary.dart';

class MonthlyReportCard extends StatelessWidget {
  final int totalExpense;
  final int averageDailyExpense;
  final int transactionCount;
  final List<TransactionCategorySummary> expenseCategorySummaries;

  const MonthlyReportCard({
    super.key,
    required this.totalExpense,
    required this.averageDailyExpense,
    required this.transactionCount,
    required this.expenseCategorySummaries,
  });

  @override
  Widget build(BuildContext context) {
    final topCategory = expenseCategorySummaries.isEmpty
        ? null
        : expenseCategorySummaries.first;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(),
            const SizedBox(height: 12),
            buildMainExpenseInfo(context, topCategory),
            const SizedBox(height: 16),
            buildReportRow(
              icon: Icons.receipt_long_outlined,
              title: 'Số giao dịch trong tháng',
              value: '$transactionCount giao dịch',
            ),
            const SizedBox(height: 8),
            buildReportRow(
              icon: Icons.calendar_today_outlined,
              title: 'Trung bình chi mỗi ngày',
              value: MoneyFormatter.formatVnd(averageDailyExpense),
            ),
            if (expenseCategorySummaries.isNotEmpty) ...[
              const SizedBox(height: 16),
              const Text(
                'Top danh mục chi tiêu',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              ...expenseCategorySummaries.take(3).map(buildCategoryRow),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildHeader() {
    return const Row(
      children: [
        Icon(Icons.analytics_outlined),
        SizedBox(width: 8),
        Text(
          'Báo cáo chi tiêu tháng',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget buildMainExpenseInfo(
    BuildContext context,
    TransactionCategorySummary? topCategory,
  ) {
    if (totalExpense <= 0 || topCategory == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
        child: const Text(
          'Tháng này chưa có khoản chi nào.',
          textAlign: TextAlign.center,
        ),
      );
    }

    final percent = (topCategory.percentage * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Bạn đã chi tổng cộng'),
          const SizedBox(height: 4),
          Text(
            MoneyFormatter.formatVnd(totalExpense),
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(
            'Chi nhiều nhất cho "${topCategory.category}" '
            'với ${MoneyFormatter.formatVnd(topCategory.totalAmount)} '
            '($percent%).',
          ),
        ],
      ),
    );
  }

  Widget buildReportRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(title)),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget buildCategoryRow(TransactionCategorySummary summary) {
    final percent = (summary.percentage * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(summary.category)),
              Text(
                '${MoneyFormatter.formatVnd(summary.totalAmount)} • $percent%',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 4),
          LinearProgressIndicator(
            value: summary.percentage,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
          ),
        ],
      ),
    );
  }
}
