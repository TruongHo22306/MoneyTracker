import 'package:flutter/material.dart';

import '../../../core/widgets/app_segment_label.dart';

import '../../../core/utils/money_formatter.dart';
import '../models/debt.dart';
import '../repositories/debt_repository.dart';

class AddDebtScreen extends StatefulWidget {
  const AddDebtScreen({super.key});

  @override
  State<AddDebtScreen> createState() => _AddDebtScreenState();
}

class _AddDebtScreenState extends State<AddDebtScreen> {
  final TextEditingController personNameController = TextEditingController();
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  String debtType = DebtTypes.lend;
  DateTime? selectedDueDate;
  bool isSaving = false;

  @override
  void dispose() {
    personNameController.dispose();
    amountController.dispose();
    noteController.dispose();
    super.dispose();
  }

  void changeDebtType(String type) {
    setState(() {
      debtType = type;
    });
  }

  Future<void> pickDueDate() async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDueDate ?? now,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 20),
    );

    if (pickedDate == null) {
      return;
    }

    setState(() {
      selectedDueDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      );
    });
  }

  void clearDueDate() {
    setState(() {
      selectedDueDate = null;
    });
  }

  Future<void> saveDebt() async {
    if (isSaving) {
      return;
    }

    final personName = personNameController.text.trim();
    final amount = parseAmount(amountController.text);
    final note = noteController.text.trim();

    if (personName.isEmpty) {
      showMessage('Vui lòng nhập tên người liên quan');
      return;
    }

    if (amount == null) {
      showMessage('Vui lòng nhập số tiền hợp lệ');
      return;
    }

    final debt = Debt(
      personName: personName,
      type: debtType,
      amount: amount,
      remainingAmount: amount,
      dueDate: selectedDueDate,
      status: DebtStatuses.unpaid,
      note: note,
      createdAt: DateTime.now(),
    );

    try {
      setState(() {
        isSaving = true;
      });

      await DebtRepository.instance.insertDebt(debt);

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

      showMessage('Không thể lưu khoản nợ');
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

  String get dueDateText {
    final dueDate = selectedDueDate;

    if (dueDate == null) {
      return 'Không đặt ngày hẹn trả';
    }

    return MoneyFormatter.formatDate(dueDate);
  }

  String get amountLabel {
    if (debtType == DebtTypes.lend) {
      return 'Số tiền người khác nợ mình';
    }

    return 'Số tiền mình nợ người khác';
  }

  String get personNameLabel {
    if (debtType == DebtTypes.lend) {
      return 'Người nợ mình';
    }

    return 'Mình nợ ai';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm khoản nợ')),
      body: AbsorbPointer(
        absorbing: isSaving,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Loại sổ nợ',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            SegmentedButton<String>(
              segments: const [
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
              selected: {debtType},
              showSelectedIcon: false,
              onSelectionChanged: (value) {
                changeDebtType(value.first);
              },
            ),
            const SizedBox(height: 20),
            TextField(
              controller: personNameController,
              decoration: InputDecoration(
                labelText: personNameLabel,
                hintText: 'Ví dụ: Nam',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.person_outline),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: amountLabel,
                hintText: 'Ví dụ: 500000',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.payments_outlined),
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: pickDueDate,
              borderRadius: BorderRadius.circular(8),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ngày hẹn trả',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_month_outlined),
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(dueDateText)),
                    if (selectedDueDate != null)
                      IconButton(
                        onPressed: clearDueDate,
                        icon: const Icon(Icons.close),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: noteController,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.newline,
              textCapitalization: TextCapitalization.sentences,
              enableSuggestions: true,
              autocorrect: true,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Ghi chú',
                hintText: 'Ví dụ: Cho mượn tiền ăn / tiền sách',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: saveDebt,
              icon: isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save),
              label: Text(isSaving ? 'Đang lưu...' : 'Lưu khoản nợ'),
            ),
          ],
        ),
      ),
    );
  }
}
