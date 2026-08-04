import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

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

  Color cardBackgroundColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return colorScheme.brightness == Brightness.dark
        ? colorScheme.surfaceContainerLow
        : colorScheme.surface;
  }

  Color titleColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurface;
  }

  Color subtitleColor(BuildContext context) {
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }

  Color mutedBackgroundColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return colorScheme.brightness == Brightness.dark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.65)
        : AppColors.surfaceVariant;
  }

  Color progressBackgroundColor(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return colorScheme.brightness == Brightness.dark
        ? colorScheme.surfaceContainerHighest
        : AppColors.surfaceVariant;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    final topCategory = expenseCategorySummaries.isEmpty
        ? null
        : expenseCategorySummaries.first;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cardBackgroundColor(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.03),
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
            buildHeader(context),
            const SizedBox(height: 14),
            buildMainExpenseInfo(context, topCategory),
            const SizedBox(height: 16),
            buildReportRow(
              context: context,
              icon: Icons.receipt_long_outlined,
              title: 'Số giao dịch trong tháng',
              value: '$transactionCount giao dịch',
            ),
            const SizedBox(height: 10),
            buildReportRow(
              context: context,
              icon: Icons.calendar_today_outlined,
              title: 'Trung bình chi mỗi ngày',
              value: MoneyFormatter.formatVnd(averageDailyExpense),
            ),
            if (expenseCategorySummaries.isNotEmpty) ...[
              const SizedBox(height: 18),
              Text(
                'Biểu đồ chi tiêu',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: titleColor(context),
                ),
              ),
              const SizedBox(height: 16),
              buildPieChart(),
              const SizedBox(height: 16),
              Text(
                'Top danh mục chi tiêu',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: titleColor(context),
                ),
              ),
              const SizedBox(height: 10),
              ...expenseCategorySummaries
                  .take(3)
                  .map((summary) => buildCategoryRow(context, summary)),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildHeader(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.analytics_outlined, color: AppColors.primaryEnd),
        const SizedBox(width: 8),
        Text(
          'Báo cáo chi tiêu tháng',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: titleColor(context),
          ),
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
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: mutedBackgroundColor(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Tháng này chưa có khoản chi nào.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: subtitleColor(context)),
        ),
      );
    }

    final percent = (topCategory.percentage * 100).round();
    const expenseCaptionColor = AppColors.expenseText;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.expenseLight,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Bạn đã chi tổng cộng',
            style: TextStyle(
              fontSize: 14,
              color: expenseCaptionColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            MoneyFormatter.formatVnd(totalExpense),
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppColors.expenseText,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Chi nhiều nhất cho "${topCategory.category}" với '
            '${MoneyFormatter.formatVnd(topCategory.totalAmount)} ($percent%).',
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: expenseCaptionColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildReportRow({
    required BuildContext context,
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
            style: TextStyle(fontSize: 14, color: subtitleColor(context)),
          ),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: titleColor(context),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildCategoryRow(
    BuildContext context,
    TransactionCategorySummary summary,
  ) {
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
                  style: TextStyle(fontSize: 14, color: titleColor(context)),
                ),
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  '${MoneyFormatter.formatVnd(summary.totalAmount)} • $percent%',
                  textAlign: TextAlign.end,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: titleColor(context),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
            value: summary.percentage,
            minHeight: 10,
            borderRadius: BorderRadius.circular(10),
            backgroundColor: progressBackgroundColor(context),
            color: AppColors.expenseEnd,
          ),
        ],
      ),
    );
  }

  Widget buildPieChart() {
    final colors = [
      AppColors.expenseEnd,
      AppColors.primaryEnd,
      AppColors.warning,
      AppColors.accent,
      AppColors.balanceEnd,
    ];

    final sections = <PieChartSectionData>[];
    final itemsToTake = expenseCategorySummaries.length > 5
        ? 5
        : expenseCategorySummaries.length;

    for (var i = 0; i < itemsToTake; i++) {
      final summary = expenseCategorySummaries[i];
      final isTop = i == 0;
      final radius = isTop ? 20.0 : 16.0;
      final percent = (summary.percentage * 100).round();

      sections.add(
        PieChartSectionData(
          color: colors[i % colors.length],
          value: summary.percentage,
          title: '$percent%',
          radius: radius,
          titleStyle: TextStyle(
            fontSize: isTop ? 11 : 9,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      );
    }

    return SizedBox(
      height: 160,
      child: PieChart(
        PieChartData(
          sectionsSpace: 2,
          centerSpaceRadius: 50,
          sections: sections,
          borderData: FlBorderData(show: false),
        ),
      ),
    );
  }
}
