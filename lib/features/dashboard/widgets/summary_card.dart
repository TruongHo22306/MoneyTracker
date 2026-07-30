import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/money_formatter.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final int amount;
  final IconData icon;
  final String? warningText;
  final LinearGradient? gradient;

  const SummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    this.warningText,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    final formattedAmount = MoneyFormatter.formatVnd(amount);
    final isNegative = amount < 0;
    final effectiveGradient = isNegative
        ? const LinearGradient(
            colors: [AppColors.expenseLight, Color(0xFFFFCDD2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : gradient ?? AppColors.primaryGradient;
    final contentColor = isNegative ? AppColors.expenseText : Colors.white;
    final titleColor = isNegative
        ? AppColors.expenseText
        : Colors.white.withValues(alpha: 0.85);
    final iconBackgroundColor = isNegative
        ? AppColors.expenseText.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.2);

    return Container(
      decoration: BoxDecoration(
        gradient: effectiveGradient,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: effectiveGradient.colors.first.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: iconBackgroundColor,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, size: 28, color: contentColor),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedAmount,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: contentColor,
                    ),
                  ),
                  if (isNegative && warningText != null) ...[
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.expenseText.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        warningText!,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.expenseText,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
