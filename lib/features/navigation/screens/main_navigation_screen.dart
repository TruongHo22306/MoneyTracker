import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../core/theme/app_colors.dart';

import '../../../core/settings/app_settings_controller.dart';
import '../../dashboard/screens/dashboard_screen.dart';
import '../../debts/screens/add_debt_screen.dart';
import '../../debts/screens/debts_screen.dart';
import '../../saving_goals/screens/add_saving_goal_screen.dart';
import '../../saving_goals/screens/saving_goals_screen.dart';
import '../../settings/screens/settings_screen.dart';
import '../../transactions/screens/add_transaction_screen.dart';
import '../../transactions/screens/transactions_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final AppSettingsController settingsController;

  const MainNavigationScreen({super.key, required this.settingsController});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int selectedIndex = 0;

  /// Mỗi lần dữ liệu thay đổi, tăng số này lên.
  /// Các màn hình con nhận reloadToken mới sẽ tự load lại database.
  int reloadToken = 0;

  String get screenTitle {
    switch (selectedIndex) {
      case 0:
        return 'Money Tracker';
      case 1:
        return 'Giao dịch';
      case 2:
        return 'Kế hoạch tiết kiệm';
      case 3:
        return 'Sổ nợ';
      case 4:
        return 'Cài đặt';
      default:
        return 'Money Tracker';
    }
  }

  bool get shouldShowFloatingActionButton {
    return selectedIndex != 4;
  }

  IconData get floatingActionButtonIcon {
    switch (selectedIndex) {
      case 2:
        return Icons.savings_outlined;
      case 3:
        return Icons.account_balance_wallet_outlined;
      case 0:
      case 1:
      default:
        return Icons.add;
    }
  }

  void onTabSelected(int index) {
    setState(() {
      selectedIndex = index;
    });
  }

  void notifyDataChanged() {
    setState(() {
      reloadToken++;
    });
  }

  Future<void> handleFloatingActionButtonPressed() async {
    if (selectedIndex == 2) {
      await openAddSavingGoalScreen();
      return;
    }

    if (selectedIndex == 3) {
      await openAddDebtScreen();
      return;
    }

    await openAddTransactionScreen();
  }

  Future<void> openAddTransactionScreen() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddTransactionScreen()),
    );

    if (saved != true) {
      return;
    }

    if (!mounted) {
      return;
    }

    notifyDataChanged();

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Đã lưu giao dịch thành công')),
    );
  }

  Future<void> openAddSavingGoalScreen() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const AddSavingGoalScreen()),
    );

    if (saved != true) {
      return;
    }

    if (!mounted) {
      return;
    }

    notifyDataChanged();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã lưu mục tiêu tiết kiệm')));
  }

  Future<void> openAddDebtScreen() async {
    final saved = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute(builder: (_) => const AddDebtScreen()));

    if (saved != true) {
      return;
    }

    if (!mounted) {
      return;
    }

    notifyDataChanged();

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Đã lưu khoản nợ')));
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      DashboardScreen(
        reloadToken: reloadToken,
        onDataChanged: notifyDataChanged,
      ),
      TransactionsScreen(
        reloadToken: reloadToken,
        onDataChanged: notifyDataChanged,
      ),
      SavingGoalsScreen(
        reloadToken: reloadToken,
        onDataChanged: notifyDataChanged,
      ),
      DebtsScreen(reloadToken: reloadToken, onDataChanged: notifyDataChanged),
      SettingsScreen(
        settingsController: widget.settingsController,
        onDataChanged: notifyDataChanged,
      ),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(screenTitle)),
      body: IndexedStack(index: selectedIndex, children: pages),
      floatingActionButton: shouldShowFloatingActionButton
          ? GestureDetector(
              onTap: handleFloatingActionButtonPressed,
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.primaryStart,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryStart.withValues(alpha: 0.4),
                      blurRadius: 0,
                      offset: const Offset(0, 4), // Flat shadow
                    ),
                  ],
                ),
                child: Icon(floatingActionButtonIcon, color: AppColors.textOnGradient, size: 28),
              ),
            ).animate(onPlay: (controller) => controller.repeat(reverse: true)).scaleXY(end: 1.05, duration: 2.seconds)
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onTabSelected,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Giao dịch',
          ),
          NavigationDestination(
            icon: Icon(Icons.savings_outlined),
            selectedIcon: Icon(Icons.savings),
            label: 'Tiết kiệm',
          ),
          NavigationDestination(
            icon: Icon(Icons.account_balance_outlined),
            selectedIcon: Icon(Icons.account_balance),
            label: 'Sổ nợ',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Cài đặt',
          ),
        ],
      ),
    );
  }
}
