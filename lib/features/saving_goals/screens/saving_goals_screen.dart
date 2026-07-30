import 'package:flutter/material.dart';

import '../../../core/utils/money_formatter.dart';
import '../models/saving_goal.dart';
import '../repositories/saving_goal_repository.dart';
import '../widgets/saving_goal_card.dart';

class SavingGoalsScreen extends StatefulWidget {
  final int reloadToken;
  final VoidCallback onDataChanged;

  const SavingGoalsScreen({
    super.key,
    required this.reloadToken,
    required this.onDataChanged,
  });

  @override
  State<SavingGoalsScreen> createState() => _SavingGoalsScreenState();
}

class _SavingGoalsScreenState extends State<SavingGoalsScreen> {
  final SavingGoalRepository savingGoalRepository =
      SavingGoalRepository.instance;

  List<SavingGoal> savingGoals = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadSavingGoals();
  }

  @override
  void didUpdateWidget(covariant SavingGoalsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.reloadToken != widget.reloadToken) {
      loadSavingGoals();
    }
  }

  Future<void> loadSavingGoals() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await savingGoalRepository.getAllSavingGoals();

      if (!mounted) {
        return;
      }

      setState(() {
        savingGoals = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      showMessage('Không thể tải mục tiêu tiết kiệm');
    }
  }

  int get totalTargetAmount {
    return savingGoalRepository.calculateTotalTargetAmount(savingGoals);
  }

  int get totalCurrentAmount {
    return savingGoalRepository.calculateTotalCurrentAmount(savingGoals);
  }

  double get totalProgress {
    if (totalTargetAmount <= 0) {
      return 0;
    }

    final value = totalCurrentAmount / totalTargetAmount;

    if (value > 1) {
      return 1;
    }

    return value;
  }

  Future<void> showUpdateProgressDialog(SavingGoal savingGoal) async {
    final id = savingGoal.id;

    if (id == null) {
      return;
    }

    final controller = TextEditingController(
      text: savingGoal.currentAmount.toString(),
    );

    final newCurrentAmount = await showDialog<int>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Cập nhật: ${savingGoal.name}'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Số tiền đã tiết kiệm hiện tại',
              hintText: 'Ví dụ: 5000000',
              border: OutlineInputBorder(),
            ),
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
                final amount = parseAmount(controller.text);

                if (amount == null) {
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

    controller.dispose();

    if (newCurrentAmount == null) {
      return;
    }

    try {
      await savingGoalRepository.updateCurrentAmount(
        id: id,
        currentAmount: newCurrentAmount,
        targetAmount: savingGoal.targetAmount,
      );

      if (!mounted) {
        return;
      }

      widget.onDataChanged();
      showMessage('Đã cập nhật tiến độ');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể cập nhật mục tiêu');
    }
  }

  Future<void> deleteSavingGoal(SavingGoal savingGoal) async {
    final id = savingGoal.id;

    if (id == null) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa mục tiêu'),
          content: Text(
            'Bạn có chắc muốn xóa mục tiêu "${savingGoal.name}" không?',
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
      await savingGoalRepository.deleteSavingGoal(id);

      if (!mounted) {
        return;
      }

      widget.onDataChanged();
      showMessage('Đã xóa mục tiêu');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể xóa mục tiêu');
    }
  }

  int? parseAmount(String value) {
    final onlyDigits = value.replaceAll(RegExp(r'[^0-9]'), '');

    if (onlyDigits.isEmpty) {
      return null;
    }

    final amount = int.tryParse(onlyDigits);

    if (amount == null || amount < 0) {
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
      onRefresh: loadSavingGoals,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
        children: [
          buildSummaryCard(),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Danh sách mục tiêu',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              Text(
                '${savingGoals.length} mục tiêu',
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
          else if (savingGoals.isEmpty)
            buildEmptyState()
          else
            ...savingGoals.map((savingGoal) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SavingGoalCard(
                  savingGoal: savingGoal,
                  onUpdateProgress: () {
                    showUpdateProgressDialog(savingGoal);
                  },
                  onDelete: () {
                    deleteSavingGoal(savingGoal);
                  },
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget buildSummaryCard() {
    final progressPercent = (totalProgress * 100).round();
    final remainingAmount = totalTargetAmount - totalCurrentAmount;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Tổng quan tiết kiệm',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: totalProgress,
              minHeight: 8,
              borderRadius: BorderRadius.circular(8),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$progressPercent%'),
                Text(
                  '${MoneyFormatter.formatVnd(totalCurrentAmount)} / ${MoneyFormatter.formatVnd(totalTargetAmount)}',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Còn thiếu: ${MoneyFormatter.formatVnd(remainingAmount < 0 ? 0 : remainingAmount)}',
            ),
          ],
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.savings_outlined,
              size: 56,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 16),
            const Text(
              'Chưa có mục tiêu tiết kiệm',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Bấm nút + để tạo mục tiêu đầu tiên, ví dụ: mua laptop, du lịch, quỹ khẩn cấp.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
