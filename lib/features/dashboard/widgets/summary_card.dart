import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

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
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: effectiveGradient.colors.first.withValues(alpha: 0.2),
            blurRadius: 0,
            offset: const Offset(0, 4), // Flat shadow
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: iconBackgroundColor,
                borderRadius: BorderRadius.circular(16),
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
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formattedAmount,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: contentColor,
                      letterSpacing: -0.5,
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
    ).animate().fadeIn(duration: 400.ms).slideY(
          begin: 0.1,
          end: 0,
          duration: 400.ms,
          curve: Curves.easeOutQuad,
        );
  }
}
