import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/category_icon_helper.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../models/app_transaction.dart';
import '../repositories/transaction_repository.dart';

class AddTransactionScreen extends StatefulWidget {
  final AppTransaction? initialTransaction;

  const AddTransactionScreen({super.key, this.initialTransaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final TextEditingController amountController = TextEditingController();
  final TextEditingController noteController = TextEditingController();

  String transactionType = TransactionTypes.expense;
  late String selectedCategory;

  late DateTime selectedDate;

  bool isSaving = false;
  bool allowPopWithoutConfirm = false;

  late String initialTransactionType;
  late String initialCategory;
  late int initialAmount;
  late String initialNote;
  late DateTime initialDate;

  final List<String> expenseCategories = const [
    'Ăn uống',
    'Đi lại',
    'Mua sắm',
    'Học tập',
    'Giải trí',
    'Nhà cửa',
    'Sức khỏe',
    'Khác',
  ];

  final List<String> incomeCategories = const [
    'Lương',
    'Thưởng',
    'Được cho',
    'Bán đồ',
    'Đầu tư',
    'Khác',
  ];

  bool get isEditMode {
    return widget.initialTransaction != null;
  }

  List<String> get currentCategories {
    final categories = transactionType == TransactionTypes.expense
        ? List<String>.from(expenseCategories)
        : List<String>.from(incomeCategories);

    if (!categories.contains(selectedCategory)) {
      categories.insert(0, selectedCategory);
    }

    return categories;
  }

  bool get hasUnsavedChanges {
    final currentAmount = parseAmount(amountController.text) ?? 0;
    final currentNote = noteController.text.trim();

    return transactionType != initialTransactionType ||
        selectedCategory != initialCategory ||
        currentAmount != initialAmount ||
        currentNote != initialNote ||
        !isSameDay(selectedDate, initialDate);
  }

  @override
  void initState() {
    super.initState();

    setupInitialValue();

    amountController.addListener(handleInputChanged);
    noteController.addListener(handleInputChanged);
  }

  void setupInitialValue() {
    final transaction = widget.initialTransaction;

    if (transaction == null) {
      final now = DateTime.now();

      transactionType = TransactionTypes.expense;
      selectedCategory = expenseCategories.first;
      selectedDate = DateTime(now.year, now.month, now.day);

      initialTransactionType = transactionType;
      initialCategory = selectedCategory;
      initialAmount = 0;
      initialNote = '';
      initialDate = selectedDate;

      return;
    }

    transactionType = transaction.type;
    selectedCategory = transaction.category;
    selectedDate = DateTime(
      transaction.transactionDate.year,
      transaction.transactionDate.month,
      transaction.transactionDate.day,
    );

    amountController.text = MoneyFormatter.formatNumber(transaction.amount);
    noteController.text = transaction.note;

    initialTransactionType = transaction.type;
    initialCategory = transaction.category;
    initialAmount = transaction.amount;
    initialNote = transaction.note.trim();
    initialDate = selectedDate;
  }

  @override
  void dispose() {
    amountController.removeListener(handleInputChanged);
    noteController.removeListener(handleInputChanged);

    amountController.dispose();
    noteController.dispose();

    super.dispose();
  }

  void handleInputChanged() {
    if (!mounted) {
      return;
    }

    setState(() {});
  }

  void changeTransactionType(String type) {
    setState(() {
      transactionType = type;
      selectedCategory = type == TransactionTypes.expense
          ? expenseCategories.first
          : incomeCategories.first;
    });
  }

  Future<void> pickTransactionDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate == null) {
      return;
    }

    setState(() {
      selectedDate = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      );
    });
  }

  Future<void> saveTransaction() async {
    if (isSaving) {
      return;
    }

    final amount = parseAmount(amountController.text);
    final note = noteController.text.trim();

    if (amount == null) {
      showMessage('Vui lòng nhập số tiền hợp lệ');
      return;
    }

    final initialTransaction = widget.initialTransaction;

    final transaction = AppTransaction(
      id: initialTransaction?.id,
      type: transactionType,
      category: selectedCategory,
      amount: amount,
      note: note,
      transactionDate: selectedDate,
      createdAt: initialTransaction?.createdAt ?? DateTime.now(),
    );

    try {
      setState(() {
        isSaving = true;
      });

      if (isEditMode) {
        await TransactionRepository.instance.updateTransaction(transaction);
      } else {
        await TransactionRepository.instance.insertTransaction(transaction);
      }

      if (!mounted) {
        return;
      }

      allowPopWithoutConfirm = true;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isSaving = false;
      });

      showMessage(
        isEditMode ? 'Không thể cập nhật giao dịch' : 'Không thể lưu giao dịch',
      );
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

  Future<bool> confirmDiscardChangesIfNeeded() async {
    if (!hasUnsavedChanges || isSaving) {
      return true;
    }

    final shouldDiscard = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Bỏ thay đổi?'),
          content: const Text(
            'Bạn có thay đổi chưa lưu. Bạn có chắc muốn thoát không?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Ở lại'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: const Text('Thoát'),
            ),
          ],
        );
      },
    );

    return shouldDiscard == true;
  }

  Future<void> closeScreen() async {
    final canClose = await confirmDiscardChangesIfNeeded();

    if (!mounted || !canClose) {
      return;
    }

    allowPopWithoutConfirm = true;
    Navigator.of(context).pop(false);
  }

  bool isSameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String get appBarTitle {
    return isEditMode ? 'Sửa giao dịch' : 'Thêm giao dịch';
  }

  String get saveButtonText {
    if (isSaving) {
      return isEditMode ? 'Đang cập nhật...' : 'Đang lưu...';
    }

    return isEditMode ? 'Cập nhật giao dịch' : 'Lưu giao dịch';
  }

  @override
  Widget build(BuildContext context) {
    final bool isExpense = transactionType == TransactionTypes.expense;

    return PopScope<bool>(
      canPop: allowPopWithoutConfirm || !hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) {
          return;
        }

        final canClose = await confirmDiscardChangesIfNeeded();

        if (!context.mounted || !canClose) {
          return;
        }

        allowPopWithoutConfirm = true;
        Navigator.of(context).pop(false);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(appBarTitle),
          leading: IconButton(
            onPressed: closeScreen,
            icon: const Icon(Icons.close),
          ),
        ),
        body: AbsorbPointer(
          absorbing: isSaving,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              const Text(
                'Loại giao dịch',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(
                    value: TransactionTypes.expense,
                    label: Text('Khoản chi'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: TransactionTypes.income,
                    label: Text('Khoản thu'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {transactionType},
                onSelectionChanged: (value) {
                  changeTransactionType(value.first);
                },
              ),
              const SizedBox(height: 20),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  const VndInputFormatter(),
                ],
                decoration: const InputDecoration(
                  labelText: 'Số tiền',
                  hintText: 'Ví dụ: 50.000',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.payments_outlined),
                  suffixText: 'đ',
                ),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                key: ValueKey('$transactionType-$selectedCategory'),
                initialValue: selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Danh mục',
                  border: const OutlineInputBorder(),
                  prefixIcon: Icon(
                    CategoryIconHelper.getTransactionIcon(
                      transactionType: transactionType,
                      category: selectedCategory,
                    ),
                  ),
                ),
                items: currentCategories.map((category) {
                  return DropdownMenuItem<String>(
                    value: category,
                    child: Row(
                      children: [
                        Icon(
                          CategoryIconHelper.getTransactionIcon(
                            transactionType: transactionType,
                            category: category,
                          ),
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Text(category),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) {
                    return;
                  }

                  setState(() {
                    selectedCategory = value;
                  });
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: pickTransactionDate,
                borderRadius: BorderRadius.circular(8),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Ngày giao dịch',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_month_outlined),
                  ),
                  child: Text(MoneyFormatter.formatDate(selectedDate)),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Ghi chú',
                  hintText: 'Ví dụ: Ăn trưa với bạn',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: saveTransaction,
                icon: isSaving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(isExpense ? Icons.save : Icons.payments),
                label: Text(saveButtonText),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
