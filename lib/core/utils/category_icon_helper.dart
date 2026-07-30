import 'package:flutter/material.dart';

import '../../features/transactions/models/app_transaction.dart';

class CategoryIconHelper {
  CategoryIconHelper._();

  static IconData getTransactionIcon({
    required String transactionType,
    required String category,
  }) {
    if (transactionType == TransactionTypes.income) {
      return getIncomeIcon(category);
    }

    return getExpenseIcon(category);
  }

  static IconData getExpenseIcon(String category) {
    switch (category) {
      case 'Ăn uống':
        return Icons.restaurant_outlined;
      case 'Đi lại':
        return Icons.directions_bus_outlined;
      case 'Mua sắm':
        return Icons.shopping_bag_outlined;
      case 'Học tập':
        return Icons.school_outlined;
      case 'Giải trí':
        return Icons.sports_esports_outlined;
      case 'Nhà cửa':
        return Icons.home_outlined;
      case 'Sức khỏe':
        return Icons.health_and_safety_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  static IconData getIncomeIcon(String category) {
    switch (category) {
      case 'Lương':
        return Icons.work_outline;
      case 'Thưởng':
        return Icons.card_giftcard_outlined;
      case 'Được cho':
        return Icons.volunteer_activism_outlined;
      case 'Bán đồ':
        return Icons.sell_outlined;
      case 'Đầu tư':
        return Icons.trending_up_outlined;
      default:
        return Icons.payments_outlined;
    }
  }
}
