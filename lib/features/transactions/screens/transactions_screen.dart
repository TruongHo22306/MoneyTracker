import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_range_helper.dart';
import '../../../core/utils/money_formatter.dart';
import '../models/app_transaction.dart';
import '../repositories/transaction_repository.dart';
import '../widgets/transaction_list_tile.dart';
import 'add_transaction_screen.dart';

class TransactionsScreen extends StatefulWidget {
  final int reloadToken;
  final VoidCallback onDataChanged;

  const TransactionsScreen({
    super.key,
    required this.reloadToken,
    required this.onDataChanged,
  });

  @override
  State<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends State<TransactionsScreen> {
  final TransactionRepository transactionRepository =
      TransactionRepository.instance;

  List<AppTransaction> transactions = [];
  bool isLoading = true;

  String periodFilter = 'month';
  String typeFilter = 'all';
  DateTime selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    loadTransactions();
  }

  @override
  void didUpdateWidget(covariant TransactionsScreen oldWidget) {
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
      final type = typeFilter == 'all' ? null : typeFilter;
      final result = await getFilteredTransactions(type: type);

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

      showMessage('Không thể tải danh sách giao dịch');
    }
  }

  Future<List<AppTransaction>> getFilteredTransactions({String? type}) {
    if (periodFilter == 'week') {
      return transactionRepository.getTransactionsByWeek(
        selectedDate,
        type: type,
      );
    }

    if (periodFilter == 'all') {
      return transactionRepository.getAllTransactions(type: type);
    }

    return transactionRepository.getTransactionsByMonth(
      selectedDate,
      type: type,
    );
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

  String get periodText {
    if (periodFilter == 'week') {
      return DateRangeHelper.formatWeekRange(selectedDate);
    }

    if (periodFilter == 'month') {
      return DateRangeHelper.formatMonth(selectedDate);
    }

    return 'Toàn bộ thời gian';
  }

  Future<void> goToPreviousPeriod() async {
    setState(() {
      if (periodFilter == 'week') {
        selectedDate = selectedDate.subtract(const Duration(days: 7));
      } else if (periodFilter == 'month') {
        selectedDate = DateTime(selectedDate.year, selectedDate.month - 1);
      }
    });

    await loadTransactions();
  }

  Future<void> goToNextPeriod() async {
    setState(() {
      if (periodFilter == 'week') {
        selectedDate = selectedDate.add(const Duration(days: 7));
      } else if (periodFilter == 'month') {
        selectedDate = DateTime(selectedDate.year, selectedDate.month + 1);
      }
    });

    await loadTransactions();
  }

  Future<void> changePeriodFilter(String value) async {
    setState(() {
      periodFilter = value;
    });

    await loadTransactions();
  }

  Future<void> changeTypeFilter(String value) async {
    setState(() {
      typeFilter = value;
    });

    await loadTransactions();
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

  Future<void> deleteTransaction(AppTransaction transaction) async {
    final id = transaction.id;

    if (id == null) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa giao dịch'),
          content: const Text('Bạn có chắc muốn xóa giao dịch này không?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Hủy'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.expenseEnd,
              ),
              child: const Text('Xóa'),
            ),
          ],
        );
      },
    );

    if (shouldDelete != true) {
      return;
    }

    try {
      await transactionRepository.deleteTransaction(id);

      if (!mounted) {
        return;
      }

      widget.onDataChanged();
      showMessage('Đã xóa giao dịch');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể xóa giao dịch');
    }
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
          buildPeriodFilterSection(),
          const SizedBox(height: 12),
          buildTypeFilterSection(),
          const SizedBox(height: 16),
          buildSummaryCard(),
          if (categorySummaries.isNotEmpty) ...[
            const SizedBox(height: 16),
            buildTopExpenseCategoryCard(),
          ],
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Danh sách giao dịch',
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
                    fontSize: 12,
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
          else
            ...transactions.map((transaction) {
              return TransactionListTile(
                transaction: transaction,
                onTap: () {
                  openEditTransactionScreen(transaction);
                },
                onLongPress: () {
                  deleteTransaction(transaction);
                },
              );
            }),
        ],
      ),
    );
  }

  Widget buildSegmentLabel(String text) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(text, maxLines: 1, softWrap: false),
    );
  }

  Widget buildPeriodFilterSection() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'week',
                  label: Text('Tuần'),
                  icon: Icon(Icons.view_week_outlined, size: 18),
                ),
                ButtonSegment(
                  value: 'month',
                  label: Text('Tháng'),
                  icon: Icon(Icons.calendar_month_rounded, size: 18),
                ),
                ButtonSegment(
                  value: 'all',
                  label: Text('Tất cả'),
                  icon: Icon(Icons.list_alt_rounded, size: 18),
                ),
              ],
              selected: {periodFilter},
              onSelectionChanged: (value) {
                changePeriodFilter(value.first);
              },
            ),
            if (periodFilter != 'all') ...[
              const SizedBox(height: 14),
              Container(
                decoration: BoxDecoration(
                  gradient: AppColors.headerGradient,
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: goToPreviousPeriod,
                      icon: const Icon(
                        Icons.chevron_left_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    Expanded(
                      child: Center(
                        child: Text(
                          periodText,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: goToNextPeriod,
                      icon: const Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget buildTypeFilterSection() {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(
          value: 'all',
          label: Text('Tất cả'),
          icon: Icon(Icons.all_inclusive_rounded, size: 18),
        ),
        ButtonSegment(
          value: TransactionTypes.income,
          label: Text('Thu'),
          icon: Icon(Icons.trending_up_rounded, size: 18),
        ),
        ButtonSegment(
          value: TransactionTypes.expense,
          label: Text('Chi'),
          icon: Icon(Icons.trending_down_rounded, size: 18),
        ),
      ],
      selected: {typeFilter},
      onSelectionChanged: (value) {
        changeTypeFilter(value.first);
      },
    );
  }

  Widget buildSummaryCard() {
    return Container(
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
          children: [
            buildSummaryHeader(),
            const SizedBox(height: 14),
            buildSummaryRow(
              icon: Icons.trending_up_rounded,
              title: 'Tổng thu',
              amount: totalIncome,
              color: AppColors.incomeText,
            ),
            const SizedBox(height: 10),
            buildSummaryRow(
              icon: Icons.trending_down_rounded,
              title: 'Tổng chi',
              amount: totalExpense,
              color: AppColors.expenseText,
            ),
            const SizedBox(height: 10),
            buildSummaryRow(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Số dư',
              amount: balance,
              color: balance < 0 ? AppColors.expenseText : AppColors.primaryEnd,
              warningText: balance < 0 ? 'Số dư âm' : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSummaryHeader() {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.accentLight,
            borderRadius: BorderRadius.circular(10),
          ),
          child: const Icon(
            Icons.summarize_outlined,
            size: 20,
            color: AppColors.primaryEnd,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            'Tổng kết: $periodText',
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildSummaryRow({
    required IconData icon,
    required String title,
    required int amount,
    required Color color,
    String? warningText,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 8),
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              MoneyFormatter.formatVnd(amount),
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
            if (warningText != null) ...[
              const SizedBox(height: 2),
              Text(
                warningText,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.expenseText,
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget buildTopExpenseCategoryCard() {
    final summaries = transactionRepository.calculateExpenseCategorySummaries(
      transactions,
    );
    final topCategory = summaries.first;
    final percent = (topCategory.percentage * 100).round();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.expenseLight,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.expenseEnd.withValues(alpha: 0.12)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.expenseText.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.category_outlined,
                color: AppColors.expenseText,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Chi nhiều nhất: ${topCategory.category}',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                '${MoneyFormatter.formatVnd(topCategory.totalAmount)} • $percent%',
                textAlign: TextAlign.end,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: AppColors.expenseText,
                ),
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
            'Không có giao dịch',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          const Text(
            'Bấm nút + để thêm giao dịch mới.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: AppColors.textHint),
          ),
        ],
      ),
    );
  }
}
