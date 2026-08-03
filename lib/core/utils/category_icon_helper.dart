import 'package:flutter/material.dart';

import '../../features/transactions/models/app_transaction.dart';

class CategoryIconHelper {
  CategoryIconHelper._();

  static const String restaurant = 'restaurant';
  static const String transport = 'transport';
  static const String shopping = 'shopping';
  static const String education = 'education';
  static const String game = 'game';
  static const String home = 'home';
  static const String health = 'health';
  static const String work = 'work';
  static const String gift = 'gift';
  static const String donation = 'donation';
  static const String sell = 'sell';
  static const String investment = 'investment';
  static const String payments = 'payments';
  static const String category = 'category';

  static const List<String> supportedIconKeys = [
    restaurant,
    transport,
    shopping,
    education,
    game,
    home,
    health,
    work,
    gift,
    donation,
    sell,
    investment,
    payments,
    category,
  ];

  static IconData getIconByKey(String iconKey) {
    switch (iconKey) {
      case restaurant:
        return Icons.restaurant_outlined;
      case transport:
        return Icons.directions_bus_outlined;
      case shopping:
        return Icons.shopping_bag_outlined;
      case education:
        return Icons.school_outlined;
      case game:
        return Icons.sports_esports_outlined;
      case home:
        return Icons.home_outlined;
      case health:
        return Icons.health_and_safety_outlined;
      case work:
        return Icons.work_outline;
      case gift:
        return Icons.card_giftcard_outlined;
      case donation:
        return Icons.volunteer_activism_outlined;
      case sell:
        return Icons.sell_outlined;
      case investment:
        return Icons.trending_up_outlined;
      case payments:
        return Icons.payments_outlined;
      case category:
      default:
        return Icons.category_outlined;
    }
  }

  static String getIconLabel(String iconKey) {
    switch (iconKey) {
      case restaurant:
        return 'Ăn uống';
      case transport:
        return 'Đi lại';
      case shopping:
        return 'Mua sắm';
      case education:
        return 'Học tập';
      case game:
        return 'Giải trí';
      case home:
        return 'Nhà cửa';
      case health:
        return 'Sức khỏe';
      case work:
        return 'Công việc';
      case gift:
        return 'Quà';
      case donation:
        return 'Được cho';
      case sell:
        return 'Bán đồ';
      case investment:
        return 'Đầu tư';
      case payments:
        return 'Tiền';
      case category:
      default:
        return 'Khác';
    }
  }

  static IconData getTransactionIcon({
    required String transactionType,
    required String category,
    String? iconKey,
  }) {
    if (iconKey != null && iconKey.trim().isNotEmpty) {
      return getIconByKey(iconKey);
    }

    if (transactionType == TransactionTypes.income) {
      return getIncomeIcon(category);
    }

    return getExpenseIcon(category);
  }

  static IconData getExpenseIcon(String categoryName) {
    switch (categoryName) {
      case 'Ăn uống':
        return getIconByKey(restaurant);
      case 'Đi lại':
        return getIconByKey(transport);
      case 'Mua sắm':
        return getIconByKey(shopping);
      case 'Học tập':
        return getIconByKey(education);
      case 'Giải trí':
        return getIconByKey(game);
      case 'Nhà cửa':
        return getIconByKey(home);
      case 'Sức khỏe':
        return getIconByKey(health);
      default:
        return getIconByKey(category);
    }
  }

  static IconData getIncomeIcon(String categoryName) {
    switch (categoryName) {
      case 'Lương':
        return getIconByKey(work);
      case 'Thưởng':
        return getIconByKey(gift);
      case 'Được cho':
        return getIconByKey(donation);
      case 'Bán đồ':
        return getIconByKey(sell);
      case 'Đầu tư':
        return getIconByKey(investment);
      default:
        return getIconByKey(payments);
    }
  }
}
