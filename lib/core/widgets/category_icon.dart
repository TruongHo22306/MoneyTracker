import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// Map category name → icon + gradient color.
/// Mỗi category chi tiêu / thu nhập sẽ có icon và màu riêng.
class CategoryIcon extends StatelessWidget {
  final String category;
  final bool isExpense;
  final double size;

  const CategoryIcon({
    super.key,
    required this.category,
    required this.isExpense,
    this.size = 42,
  });

  @override
  Widget build(BuildContext context) {
    final config = _getCategoryConfig(category, isExpense);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            config.color.withValues(alpha: 0.15),
            config.color.withValues(alpha: 0.25),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(config.icon, color: config.color, size: size * 0.5),
    );
  }

  static _CategoryConfig _getCategoryConfig(String category, bool isExpense) {
    if (isExpense) {
      return _expenseCategories[category] ?? _defaultExpense;
    }

    return _incomeCategories[category] ?? _defaultIncome;
  }

  // ── Expense categories ──
  static final Map<String, _CategoryConfig> _expenseCategories = {
    'Ăn uống': _CategoryConfig(Icons.restaurant_rounded, Color(0xFFFF6B6B)),
    'Đi lại': _CategoryConfig(Icons.directions_car_rounded, Color(0xFF4ECDC4)),
    'Mua sắm': _CategoryConfig(Icons.shopping_bag_rounded, Color(0xFFFF9F43)),
    'Học tập': _CategoryConfig(Icons.school_rounded, Color(0xFF54A0FF)),
    'Giải trí': _CategoryConfig(
      Icons.sports_esports_rounded,
      Color(0xFFA55EEA),
    ),
    'Nhà cửa': _CategoryConfig(Icons.home_rounded, Color(0xFF2ED573)),
    'Sức khỏe': _CategoryConfig(Icons.favorite_rounded, Color(0xFFFF6B81)),
    'Khác': _CategoryConfig(Icons.more_horiz_rounded, Color(0xFF778CA3)),
  };

  // ── Income categories ──
  static final Map<String, _CategoryConfig> _incomeCategories = {
    'Lương': _CategoryConfig(
      Icons.account_balance_wallet_rounded,
      Color(0xFF2DC653),
    ),
    'Thưởng': _CategoryConfig(Icons.card_giftcard_rounded, Color(0xFFFFD93D)),
    'Được cho': _CategoryConfig(
      Icons.volunteer_activism_rounded,
      Color(0xFFFF6B6B),
    ),
    'Bán đồ': _CategoryConfig(Icons.storefront_rounded, Color(0xFF4ECDC4)),
    'Đầu tư': _CategoryConfig(Icons.trending_up_rounded, Color(0xFF54A0FF)),
    'Khác': _CategoryConfig(Icons.more_horiz_rounded, AppColors.incomeEnd),
  };

  static final _defaultExpense = _CategoryConfig(
    Icons.remove_circle_outline_rounded,
    AppColors.expenseEnd,
  );

  static final _defaultIncome = _CategoryConfig(
    Icons.add_circle_outline_rounded,
    AppColors.incomeEnd,
  );
}

class _CategoryConfig {
  final IconData icon;
  final Color color;

  const _CategoryConfig(this.icon, this.color);
}
