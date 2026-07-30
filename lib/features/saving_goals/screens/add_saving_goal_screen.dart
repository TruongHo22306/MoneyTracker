import 'package:flutter/material.dart';

import '../../../core/utils/money_formatter.dart';
import '../models/saving_goal.dart';
import '../repositories/saving_goal_repository.dart';

class AddSavingGoalScreen extends StatefulWidget {
  const AddSavingGoalScreen({super.key});

  @override
  State<AddSavingGoalScreen> createState() => _AddSavingGoalScreenState();
}

class _AddSavingGoalScreenState extends State<AddSavingGoalScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController targetAmountController = TextEditingController();
  final TextEditingController currentAmountController = TextEditingController();

  DateTime? selectedDeadline;
  bool isSaving = false;

  @override
  void dispose() {
    nameController.dispose();
    targetAmountController.dispose();
    currentAmountController.dispose();
    super.dispose();
  }

  Future<void> pickDeadline() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDeadline ?? now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 20),
    );

    if (pickedDate == null) {
      return;
    }

    setState(() {
      selectedDeadline = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      );
    });
  }

  void clearDeadline() {
    setState(() {
      selectedDeadline = null;
    });
  }

  Future<void> saveSavingGoal() async {
    if (isSaving) {
      return;
    }

    final name = nameController.text.trim();
    final targetAmount = parseAmount(targetAmountController.text);
    final currentAmount = parseAmount(currentAmountController.text) ?? 0;

    if (name.isEmpty) {
      showMessage('Vui lòng nhập tên mục tiêu');
      return;
    }

    if (targetAmount == null) {
      showMessage('Vui lòng nhập số tiền mục tiêu hợp lệ');
      return;
    }

    if (currentAmount < 0) {
      showMessage('Số tiền đã tiết kiệm không hợp lệ');
      return;
    }

    final status = currentAmount >= targetAmount
        ? SavingGoalStatuses.completed
        : SavingGoalStatuses.active;

    final savingGoal = SavingGoal(
      name: name,
      targetAmount: targetAmount,
      currentAmount: currentAmount,
      deadline: selectedDeadline,
      status: status,
      createdAt: DateTime.now(),
    );

    try {
      setState(() {
        isSaving = true;
      });

      await SavingGoalRepository.instance.insertSavingGoal(savingGoal);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isSaving = false;
      });

      showMessage('Không thể lưu mục tiêu tiết kiệm');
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

  String get deadlineText {
    final deadline = selectedDeadline;

    if (deadline == null) {
      return 'Không đặt deadline';
    }

    return MoneyFormatter.formatDate(deadline);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm mục tiêu tiết kiệm')),
      body: AbsorbPointer(
        absorbing: isSaving,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Tên mục tiêu',
                hintText: 'Ví dụ: Mua laptop',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.flag_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: targetAmountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Số tiền mục tiêu',
                hintText: 'Ví dụ: 20000000',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.savings_outlined),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: currentAmountController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Đã tiết kiệm được',
                hintText: 'Ví dụ: 5000000',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: pickDeadline,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Deadline',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(deadlineText)),
                    if (selectedDeadline != null)
                      IconButton(
                        onPressed: clearDeadline,
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: saveSavingGoal,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isSaving ? 'Đang lưu...' : 'Lưu mục tiêu'),
            ),
          ],
        ),
      ),
    );
  }
}
