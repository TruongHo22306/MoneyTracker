import 'package:flutter/material.dart';

import '../../../core/widgets/app_segment_label.dart';

import '../../../core/utils/category_icon_helper.dart';
import '../../transactions/models/app_transaction.dart';
import '../models/transaction_category.dart';
import '../repositories/category_repository.dart';
import '../widgets/category_icon_picker.dart';

class CategoryManagementScreen extends StatefulWidget {
  const CategoryManagementScreen({super.key});

  @override
  State<CategoryManagementScreen> createState() =>
      _CategoryManagementScreenState();
}

class _CategoryManagementScreenState extends State<CategoryManagementScreen> {
  final CategoryRepository categoryRepository = CategoryRepository.instance;

  List<TransactionCategory> categories = [];
  bool isLoading = true;

  String typeFilter = TransactionTypes.expense;
  bool showInactive = false;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await categoryRepository.getCategories(
        type: typeFilter,
        includeInactive: showInactive,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        categories = result;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });

      showMessage('Không thể tải danh mục');
    }
  }

  Future<void> changeTypeFilter(String type) async {
    setState(() {
      typeFilter = type;
    });

    await loadCategories();
  }

  Future<void> toggleShowInactive(bool value) async {
    setState(() {
      showInactive = value;
    });

    await loadCategories();
  }

  Future<void> openCategoryDialog({
    TransactionCategory? initialCategory,
  }) async {
    final nameController = TextEditingController(
      text: initialCategory?.name ?? '',
    );

    String categoryType = initialCategory?.type ?? typeFilter;
    String selectedIconKey =
        initialCategory?.iconKey ?? CategoryIconHelper.category;

    final saved = await showDialog<bool>(
      context: context,
      builder: (context) {
        String? errorText;
        bool isSaving = false;

        return StatefulBuilder(
          builder: (context, setDialogState) {
            Future<void> saveCategory() async {
              if (isSaving) {
                return;
              }

              final name = nameController.text.trim();

              if (name.isEmpty) {
                setDialogState(() {
                  errorText = 'Vui lòng nhập tên danh mục';
                });
                return;
              }

              final exists = await categoryRepository.hasCategoryWithName(
                name: name,
                type: categoryType,
                exceptId: initialCategory?.id,
              );

              if (exists) {
                setDialogState(() {
                  errorText = 'Danh mục này đã tồn tại';
                });
                return;
              }

              setDialogState(() {
                isSaving = true;
              });

              try {
                if (initialCategory == null) {
                  await categoryRepository.insertCategory(
                    TransactionCategory(
                      name: name,
                      type: categoryType,
                      iconKey: selectedIconKey,
                      isDefault: false,
                      isActive: true,
                      createdAt: DateTime.now(),
                    ),
                  );
                } else {
                  await categoryRepository.updateCategory(
                    initialCategory.copyWith(
                      name: name,
                      type: categoryType,
                      iconKey: selectedIconKey,
                      isActive: true,
                    ),
                  );
                }

                if (!context.mounted) {
                  return;
                }

                Navigator.of(context).pop(true);
              } catch (error) {
                if (!context.mounted) {
                  return;
                }

                setDialogState(() {
                  isSaving = false;
                  errorText = 'Không thể lưu danh mục';
                });
              }
            }

            return AlertDialog(
              title: Text(
                initialCategory == null ? 'Thêm danh mục' : 'Sửa danh mục',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SegmentedButton<String>(
                      segments: const [
                        ButtonSegment(
                          value: TransactionTypes.expense,
                          label: AppSegmentLabel('Khoản chi'),
                          icon: Icon(Icons.trending_down),
                        ),
                        ButtonSegment(
                          value: TransactionTypes.income,
                          label: AppSegmentLabel('Khoản thu'),
                          icon: Icon(Icons.trending_up),
                        ),
                      ],
                      selected: {categoryType},
                      showSelectedIcon: false,
                      onSelectionChanged: initialCategory == null
                          ? (value) {
                              setDialogState(() {
                                categoryType = value.first;
                              });
                            }
                          : null,
                    ),

                    const SizedBox(height: 16),

                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Tên danh mục',
                        hintText: 'Ví dụ: Cà phê',
                        border: const OutlineInputBorder(),
                        errorText: errorText,
                      ),
                    ),

                    const SizedBox(height: 16),

                    Align(
                      alignment: Alignment.centerLeft,
                      child: Text(
                        'Icon',
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),

                    const SizedBox(height: 8),

                    CategoryIconPicker(
                      selectedIconKey: selectedIconKey,
                      onChanged: (iconKey) {
                        setDialogState(() {
                          selectedIconKey = iconKey;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: isSaving
                      ? null
                      : () {
                          Navigator.of(context).pop(false);
                        },
                  child: const Text('Hủy'),
                ),
                FilledButton(
                  onPressed: isSaving ? null : saveCategory,
                  child: Text(isSaving ? 'Đang lưu...' : 'Lưu'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();

    if (saved != true) {
      return;
    }

    await loadCategories();

    if (!mounted) {
      return;
    }

    showMessage(
      initialCategory == null ? 'Đã thêm danh mục' : 'Đã cập nhật danh mục',
    );
  }

  Future<void> deactivateCategory(TransactionCategory category) async {
    final id = category.id;

    if (id == null) {
      return;
    }

    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Xóa danh mục'),
          content: Text(
            'Danh mục "${category.name}" sẽ bị ẩn khỏi màn hình thêm giao dịch. '
            'Các giao dịch cũ vẫn được giữ nguyên.',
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
      await categoryRepository.deactivateCategory(id);
      await loadCategories();

      if (!mounted) {
        return;
      }

      showMessage('Đã xóa danh mục');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể xóa danh mục');
    }
  }

  Future<void> reactivateCategory(TransactionCategory category) async {
    final id = category.id;

    if (id == null) {
      return;
    }

    try {
      await categoryRepository.reactivateCategory(id);
      await loadCategories();

      if (!mounted) {
        return;
      }

      showMessage('Đã khôi phục danh mục');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể khôi phục danh mục');
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String get typeTitle {
    return typeFilter == TransactionTypes.expense ? 'Khoản chi' : 'Khoản thu';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý danh mục')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          openCategoryDialog();
        },
        child: const Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: loadCategories,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            buildFilterSection(),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Danh mục $typeTitle',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  '${categories.length} mục',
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
            else if (categories.isEmpty)
              buildEmptyState()
            else
              ...categories.map(buildCategoryTile),
          ],
        ),
      ),
    );
  }

  Widget buildFilterSection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: TransactionTypes.expense,
                  label: AppSegmentLabel('Khoản chi'),
                  icon: Icon(Icons.trending_down),
                ),
                ButtonSegment(
                  value: TransactionTypes.income,
                  label: AppSegmentLabel('Khoản thu'),
                  icon: Icon(Icons.trending_up),
                ),
              ],
              selected: {typeFilter},
              showSelectedIcon: false,
              onSelectionChanged: (value) {
                changeTypeFilter(value.first);
              },
            ),
            const SizedBox(height: 8),
            SwitchListTile(
              value: showInactive,
              onChanged: toggleShowInactive,
              title: const Text('Hiển thị danh mục đã xóa'),
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryTile(TransactionCategory category) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          child: Icon(CategoryIconHelper.getIconByKey(category.iconKey)),
        ),
        title: Text(category.name),
        subtitle: Text(
          category.isActive
              ? category.isDefault
                    ? 'Mặc định'
                    : 'Tự tạo'
              : 'Đã xóa',
        ),
        trailing: Wrap(
          spacing: 4,
          children: [
            IconButton(
              onPressed: category.isActive
                  ? () {
                      openCategoryDialog(initialCategory: category);
                    }
                  : null,
              icon: const Icon(Icons.edit_outlined),
            ),
            if (category.isActive)
              IconButton(
                onPressed: () {
                  deactivateCategory(category);
                },
                icon: const Icon(Icons.delete_outline),
              )
            else
              IconButton(
                onPressed: () {
                  reactivateCategory(category);
                },
                icon: const Icon(Icons.restore),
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
              Icons.category_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            const Text(
              'Chưa có danh mục nào',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 6),
            const Text(
              'Bấm nút + để thêm danh mục mới.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
