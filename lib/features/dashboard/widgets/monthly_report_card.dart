import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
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

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildHeader(),
            const SizedBox(height: 14),
            buildMainExpenseInfo(topCategory),
            const SizedBox(height: 16),
            buildReportRow(
              icon: Icons.receipt_long_outlined,
              title: 'Số giao dịch trong tháng',
              value: '$transactionCount giao dịch',
            ),
            const SizedBox(height: 10),
            buildReportRow(
              icon: Icons.calendar_today_outlined,
              title: 'Trung bình chi mỗi ngày',
              value: MoneyFormatter.formatVnd(averageDailyExpense),
            ),
            if (expenseCategorySummaries.isNotEmpty) ...[
              const SizedBox(height: 18),
              const Text(
                'Top danh mục chi tiêu',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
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
        Icon(Icons.analytics_outlined, color: AppColors.primaryEnd),
        SizedBox(width: 8),
        Text(
          'Báo cáo chi tiêu tháng',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget buildMainExpenseInfo(TransactionCategorySummary? topCategory) {
    if (totalExpense <= 0 || topCategory == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Text(
          'Tháng này chưa có khoản chi nào.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
        ),
      );
    }

    final percent = (topCategory.percentage * 100).round();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.expenseLight,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Bạn đã chi tổng cộng',
            style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 4),
          Text(
            MoneyFormatter.formatVnd(totalExpense),
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: AppColors.expenseText,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Chi nhiều nhất cho "${topCategory.category}" với '
            '${MoneyFormatter.formatVnd(topCategory.totalAmount)} ($percent%).',
            style: const TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColors.textSecondary,
            ),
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
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: AppColors.accentLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primaryEnd),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildCategoryRow(TransactionCategorySummary summary) {
    final percent = (summary.percentage * 100).round();

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  summary.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  '${MoneyFormatter.formatVnd(summary.totalAmount)} • $percent%',
                  textAlign: TextAlign.end,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: summary.percentage,
            minHeight: 6,
            borderRadius: BorderRadius.circular(6),
            backgroundColor: AppColors.surfaceVariant,
            color: AppColors.expenseEnd,
          ),
        ],
      ),
    );
  }
}
