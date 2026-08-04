import 'package:flutter/material.dart';

import '../../../core/widgets/app_segment_label.dart';
import 'package:flutter/services.dart';

import '../../../core/utils/category_icon_helper.dart';
import '../../../core/utils/money_formatter.dart';
import '../../../core/utils/vnd_input_formatter.dart';
import '../../categories/models/transaction_category.dart';
import '../../categories/repositories/category_repository.dart';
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

  final CategoryRepository categoryRepository = CategoryRepository.instance;

  String transactionType = TransactionTypes.expense;
  TransactionCategory? selectedCategory;

  List<TransactionCategory> categories = [];

  late DateTime selectedDate;

  bool isLoadingCategories = true;
  bool isSaving = false;
  bool allowPopWithoutConfirm = false;

  late String initialTransactionType;
  late int? initialCategoryId;
  late String initialCategoryName;
  late int initialAmount;
  late String initialNote;
  late DateTime initialDate;

  bool get isEditMode {
    return widget.initialTransaction != null;
  }

  bool get hasUnsavedChanges {
    final currentAmount = parseAmount(amountController.text) ?? 0;
    final currentNote = noteController.text.trim();

    return transactionType != initialTransactionType ||
        selectedCategory?.id != initialCategoryId ||
        selectedCategory?.name != initialCategoryName ||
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

    loadCategories();
  }

  void setupInitialValue() {
    final transaction = widget.initialTransaction;

    if (transaction == null) {
      final now = DateTime.now();

      transactionType = TransactionTypes.expense;
      selectedDate = DateTime(now.year, now.month, now.day);

      initialTransactionType = transactionType;
      initialCategoryId = null;
      initialCategoryName = '';
      initialAmount = 0;
      initialNote = '';
      initialDate = selectedDate;

      return;
    }

    transactionType = transaction.type;
    selectedDate = DateTime(
      transaction.transactionDate.year,
      transaction.transactionDate.month,
      transaction.transactionDate.day,
    );

    amountController.text = MoneyFormatter.formatNumber(transaction.amount);
    noteController.text = transaction.note;

    initialTransactionType = transaction.type;
    initialCategoryId = transaction.categoryId;
    initialCategoryName = transaction.category;
    initialAmount = transaction.amount;
    initialNote = transaction.note.trim();
    initialDate = selectedDate;
  }

  Future<void> loadCategories() async {
    setState(() {
      isLoadingCategories = true;
    });

    try {
      final result = await categoryRepository.getCategories(
        type: transactionType,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        categories = result;
        selectedCategory = resolveSelectedCategory(result);
        isLoadingCategories = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoadingCategories = false;
      });

      showMessage('Không thể tải danh mục');
    }
  }

  TransactionCategory? resolveSelectedCategory(
    List<TransactionCategory> availableCategories,
  ) {
    if (availableCategories.isEmpty) {
      return null;
    }

    final currentSelectedCategory = selectedCategory;

    if (currentSelectedCategory != null) {
      final existing = availableCategories.where(
        (category) => category.id == currentSelectedCategory.id,
      );

      if (existing.isNotEmpty) {
        return existing.first;
      }
    }

    final initialTransaction = widget.initialTransaction;

    if (initialTransaction != null &&
        initialTransaction.type == transactionType &&
        initialTransaction.categoryId != null) {
      final matchedById = availableCategories.where(
        (category) => category.id == initialTransaction.categoryId,
      );

      if (matchedById.isNotEmpty) {
        return matchedById.first;
      }
    }

    if (initialTransaction != null &&
        initialTransaction.type == transactionType) {
      final matchedByName = availableCategories.where(
        (category) => category.name == initialTransaction.category,
      );

      if (matchedByName.isNotEmpty) {
        return matchedByName.first;
      }
    }

    return availableCategories.first;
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

  Future<void> changeTransactionType(String type) async {
    setState(() {
      transactionType = type;
      selectedCategory = null;
    });

    await loadCategories();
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

    final category = selectedCategory;

    if (category == null) {
      showMessage('Vui lòng chọn danh mục');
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
      categoryId: category.id,
      category: category.name,
      categoryIconKey: category.iconKey,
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
                    label: AppSegmentLabel('Khoản chi'),
                    icon: Icon(Icons.remove_circle_outline),
                  ),
                  ButtonSegment(
                    value: TransactionTypes.income,
                    label: AppSegmentLabel('Khoản thu'),
                    icon: Icon(Icons.add_circle_outline),
                  ),
                ],
                selected: {transactionType},
                showSelectedIcon: false,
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

              buildCategoryField(),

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
                keyboardType: TextInputType.multiline,
                textInputAction: TextInputAction.newline,
                textCapitalization: TextCapitalization.sentences,
                enableSuggestions: true,
                autocorrect: true,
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
                onPressed: isLoadingCategories ? null : saveTransaction,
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

  Widget buildCategoryField() {
    if (isLoadingCategories) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: 'Danh mục',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.category_outlined),
        ),
        child: Row(
          children: [
            Icon(Icons.hourglass_empty_outlined, size: 20),
            SizedBox(width: 12),
            Text('Đang tải danh mục...'),
          ],
        ),
      );
    }

    if (categories.isEmpty) {
      return const InputDecorator(
        decoration: InputDecoration(
          labelText: 'Danh mục',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Icons.category_outlined),
        ),
        child: Text('Chưa có danh mục phù hợp'),
      );
    }

    return DropdownButtonFormField<int>(
      key: ValueKey(
        '$transactionType-${selectedCategory?.id}-${categories.length}',
      ),
      initialValue: selectedCategory?.id,
      decoration: InputDecoration(
        labelText: 'Danh mục',
        border: const OutlineInputBorder(),
        prefixIcon: Icon(
          CategoryIconHelper.getIconByKey(
            selectedCategory?.iconKey ?? CategoryIconHelper.category,
          ),
        ),
      ),
      items: categories.map((category) {
        return DropdownMenuItem<int>(
          value: category.id,
          child: Row(
            children: [
              Icon(CategoryIconHelper.getIconByKey(category.iconKey), size: 20),
              const SizedBox(width: 8),
              Text(category.name),
            ],
          ),
        );
      }).toList(),
      onChanged: (categoryId) {
        if (categoryId == null) {
          return;
        }

        final matchedCategory = categories.firstWhere(
          (category) => category.id == categoryId,
        );

        setState(() {
          selectedCategory = matchedCategory;
        });
      },
    );
  }
}
