import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../transactions/screens/add_transaction_screen.dart';
import '../../../core/utils/date_range_helper.dart';
import '../../transactions/models/app_transaction.dart';
import '../../transactions/repositories/transaction_repository.dart';
import '../../transactions/widgets/transaction_list_tile.dart';
import '../widgets/monthly_report_card.dart';
import '../widgets/summary_card.dart';

class DashboardScreen extends StatefulWidget {
  final int reloadToken;
  final VoidCallback onDataChanged;

  const DashboardScreen({
    super.key,
    required this.reloadToken,
    required this.onDataChanged,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final TransactionRepository transactionRepository =
      TransactionRepository.instance;

  List<AppTransaction> transactions = [];
  bool isLoading = true;

  DateTime selectedMonth = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  @override
  void didUpdateWidget(covariant DashboardScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.reloadToken != widget.reloadToken) {
      loadTransactions();
    }
  }

  Future<void> loadTransactions() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await transactionRepository.getTransactionsByMonth(
        selectedMonth,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        transactions = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      showMessage('Không thể tải dữ liệu Dashboard');
    }
  }

  Future<void> openEditTransactionScreen(AppTransaction transaction) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) {
          return AddTransactionScreen(initialTransaction: transaction);
        },
      ),
    );

    if (saved != true) {
      return;
    }

    widget.onDataChanged();

    if (!mounted) {
      return;
    }

    showMessage('Đã cập nhật giao dịch');
  }

  int get totalIncome {
    return transactionRepository.calculateTotalIncome(transactions);
  }

  int get totalExpense {
    return transactionRepository.calculateTotalExpense(transactions);
  }

  int get balance {
    return transactionRepository.calculateBalance(transactions);
  }

  int get averageDailyExpense {
    final days = DateRangeHelper.daysInMonth(selectedMonth);

    if (days <= 0) {
      return 0;
    }

    return (totalExpense / days).round();
  }

  List<AppTransaction> get recentTransactions {
    return transactions.take(5).toList();
  }

  String get selectedMonthText {
    return DateRangeHelper.formatMonth(selectedMonth);
  }

  String get greetingText {
    final hour = DateTime.now().hour;

    if (hour < 12) {
      return 'Chào buổi sáng';
    }

    if (hour < 18) {
      return 'Chào buổi chiều';
    }

    return 'Chào buổi tối';
  }

  Future<void> goToPreviousMonth() async {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month - 1);
    });

    await loadTransactions();
  }

  Future<void> goToNextMonth() async {
    setState(() {
      selectedMonth = DateTime(selectedMonth.year, selectedMonth.month + 1);
    });

    await loadTransactions();
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final categorySummaries = transactionRepository
        .calculateExpenseCategorySummaries(transactions);

    return RefreshIndicator(
      onRefresh: loadTransactions,
      color: AppColors.primaryEnd,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [
          Text(
            greetingText,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Quản lý chi tiêu thông minh',
            style: TextStyle(fontSize: 14, color: AppColors.textHint),
          ),
          const SizedBox(height: 20),
          buildMonthSelector(),
          const SizedBox(height: 20),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Column(
              key: ValueKey(
                'summary_${selectedMonth.month}_${selectedMonth.year}_${transactions.length}',
              ),
              children: [
                SummaryCard(
                  title: 'Tổng thu',
                  amount: totalIncome,
                  icon: Icons.trending_up_rounded,
                  gradient: AppColors.incomeGradient,
                ),
                const SizedBox(height: 12),
                SummaryCard(
                  title: 'Tổng chi',
                  amount: totalExpense,
                  icon: Icons.trending_down_rounded,
                  gradient: AppColors.expenseGradient,
                ),
                const SizedBox(height: 12),
                SummaryCard(
                  title: 'Số dư',
                  amount: balance,
                  icon: Icons.account_balance_wallet_rounded,
                  gradient: AppColors.balanceGradient,
                  warningText: balance < 0 ? 'Số dư âm' : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MonthlyReportCard(
            totalExpense: totalExpense,
            averageDailyExpense: averageDailyExpense,
            transactionCount: transactions.length,
            expenseCategorySummaries: categorySummaries,
          ),
          const SizedBox(height: 28),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Giao dịch gần đây',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppColors.accentLight,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '${transactions.length} giao dịch',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primaryEnd,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(32),
                child: CircularProgressIndicator(
                  color: AppColors.primaryEnd,
                  strokeWidth: 3,
                ),
              ),
            )
          else if (transactions.isEmpty)
            buildEmptyState()
          else ...[
            ...recentTransactions.map((transaction) {
              return TransactionListTile(
                transaction: transaction,
                onTap: () {
                  openEditTransactionScreen(transaction);
                },
              );
            }),
            if (transactions.length > 5)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(
                  child: Text(
                    'Xem thêm ${transactions.length - 5} giao dịch tại tab Giao dịch',
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.primaryEnd,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget buildMonthSelector() {
    return Container(
      decoration: BoxDecoration(
        gradient: AppColors.headerGradient,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryEnd.withValues(alpha: 0.25),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 14),
        child: Row(
          children: [
            IconButton(
              onPressed: goToPreviousMonth,
              icon: const Icon(
                Icons.chevron_left_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
            Expanded(
              child: Column(
                children: [
                  Text(
                    'Thống kê tháng',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    selectedMonthText,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: goToNextMonth,
              icon: const Icon(
                Icons.chevron_right_rounded,
                color: Colors.white,
                size: 28,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.accentLight,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 32,
              color: AppColors.primaryEnd,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Chưa có giao dịch nào',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Bấm nút + để thêm khoản thu\nhoặc khoản chi đầu tiên.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textHint,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
