import 'package:flutter/material.dart';

import '../../../core/widgets/app_segment_label.dart';

import '../../../core/widgets/app_empty_state.dart';

import '../../../core/utils/money_formatter.dart';
import '../models/debt.dart';
import '../repositories/debt_repository.dart';
import '../widgets/debt_card.dart';

class DebtsScreen extends StatefulWidget {
  final int reloadToken;
  final VoidCallback onDataChanged;

  const DebtsScreen({
    super.key,
    required this.reloadToken,
    required this.onDataChanged,
  });

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  final DebtRepository debtRepository = DebtRepository.instance;

  List<Debt> debts = [];
  bool isLoading = true;
  String filterMode = 'all';

  @override
  void initState() {
    super.initState();
    loadDebts();
  }

  @override
  void didUpdateWidget(covariant DebtsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.reloadToken != widget.reloadToken) {
      loadDebts();
    }
  }

  Future<void> loadDebts() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = filterMode == 'all'
          ? await debtRepository.getAllDebts()
          : await debtRepository.getDebtsByType(filterMode);

      if (!mounted) {
        return;
      }

      setState(() {
        debts = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      showMessage('Không thể tải sổ nợ');
    }
  }

  Future<void> changeFilterMode(String mode) async {
    setState(() {
      filterMode = mode;
    });

    await loadDebts();
  }

  int get totalLendRemaining {
    return debtRepository.calculateTotalLendRemaining(debts);
  }

  int get totalBorrowRemaining {
    return debtRepository.calculateTotalBorrowRemaining(debts);
  }

  int get netBalance {
    return debtRepository.calculateNetDebtBalance(debts);
  }

  Future<void> showAddPaymentDialog(Debt debt) async {
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    final paymentAmount = await showDialog<int>(
      context: context,
      builder: (context) {
        String? errorText;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(debt.isLend ? 'Đã nhận tiền' : 'Đã trả tiền'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Còn lại: ${MoneyFormatter.formatVnd(debt.remainingAmount)}',
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Số tiền thanh toán',
                      hintText: 'Ví dụ: 100000',
                      border: const OutlineInputBorder(),
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    keyboardType: TextInputType.multiline,
                    textInputAction: TextInputAction.newline,
                    textCapitalization: TextCapitalization.sentences,
                    enableSuggestions: true,
                    autocorrect: true,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Ghi chú',
                      hintText: 'Ví dụ: Trả lần 1',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: () {
                    final amount = parseAmount(amountController.text);

                    if (amount == null) {
                      setDialogState(() {
                        errorText = 'Số tiền không hợp lệ';
                      });
                      return;
                    }

                    if (amount > debt.remainingAmount) {
                      setDialogState(() {
                        errorText = 'Không được lớn hơn số tiền còn lại';
                      });
                      return;
                    }

                    Navigator.of(context).pop(amount);
                  },
                  child: const Text('Lưu'),
                ),
              ],
            );
          },
        );
      },
    );

    final note = noteController.text.trim();

    amountController.dispose();
    noteController.dispose();

    if (paymentAmount == null) {
      return;
    }

    try {
      await debtRepository.addPaymentToDebt(
        debt: debt,
        paymentAmount: paymentAmount,
        paymentDate: DateTime.now(),
        note: note,
      );

      if (!mounted) {
        return;
      }

      widget.onDataChanged();
      showMessage('Đã cập nhật thanh toán');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể cập nhật thanh toán');
    }
  }

  Future<void> deleteDebt(Debt debt) async {
    final id = debt.id;

    if (id == null) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa khoản nợ'),
          content: Text(
            'Bạn có chắc muốn xóa khoản nợ với "${debt.personName}" không?',
          ),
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
      await debtRepository.deleteDebt(id);

      if (!mounted) {
        return;
      }

      widget.onDataChanged();
      showMessage('Đã xóa khoản nợ');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể xóa khoản nợ');
    }
  }

  int? parseAmount(String value) {
    final onlyDigits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (onlyDigits.isEmpty) {
      return null;
    }

    final amount = int.tryParse(onlyDigits);

    if (amount == null || amount <= 0) {
      return null;
    }

    return amount;
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: loadDebts,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          buildSummaryCard(),
          const SizedBox(height: 16),
          buildFilterSection(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Danh sách sổ nợ',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                '${debts.length} khoản',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (debts.isEmpty)
            buildEmptyState()
          else
            ...debts.map((debt) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: DebtCard(
                  debt: debt,
                  onAddPayment: () {
                    showAddPaymentDialog(debt);
                  },
                  onDelete: () {
                    deleteDebt(debt);
                  },
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget buildSummaryCard() {
    final netText = MoneyFormatter.formatVnd(netBalance.abs());

    String netDescription;

    if (netBalance > 0) {
      netDescription = 'Người khác còn nợ mình nhiều hơn $netText';
    } else if (netBalance < 0) {
      netDescription = 'Mình còn nợ người khác nhiều hơn $netText';
    } else {
      netDescription = 'Hai chiều nợ đang cân bằng';
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tổng quan sổ nợ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            buildSummaryRow(
              title: 'Người khác còn nợ mình',
              amount: totalLendRemaining,
              icon: Icons.call_received_outlined,
            ),
            const SizedBox(height: 8),
            buildSummaryRow(
              title: 'Mình còn nợ người khác',
              amount: totalBorrowRemaining,
              icon: Icons.call_made_outlined,
            ),
            const SizedBox(height: 12),
            Text(
              netDescription,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSummaryRow({
    required String title,
    required int amount,
    required IconData icon,
  }) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Expanded(child: Text(title)),
        Text(
          MoneyFormatter.formatVnd(amount),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget buildFilterSection() {
    return SegmentedButton<String>(
      segments: const [
        ButtonSegment(
          value: 'all',
          label: AppSegmentLabel('Tất cả'),
          icon: Icon(Icons.list_alt_outlined),
        ),
        ButtonSegment(
          value: DebtTypes.lend,
          label: AppSegmentLabel('Ai nợ mình'),
          icon: Icon(Icons.call_received_outlined),
        ),
        ButtonSegment(
          value: DebtTypes.borrow,
          label: AppSegmentLabel('Mình nợ ai'),
          icon: Icon(Icons.call_made_outlined),
        ),
      ],
      selected: {filterMode},
      showSelectedIcon: false,
      onSelectionChanged: (value) {
        changeFilterMode(value.first);
      },
    );
  }

  Widget buildEmptyState() {
    return const AppEmptyState(
      icon: Icons.account_balance_outlined,
      title: 'Chưa có khoản nợ nào',
      message:
          'Thêm khoản “ai nợ mình” hoặc “mình nợ ai” để theo dõi số tiền còn lại và trạng thái thanh toán.',
    );
  }
}
