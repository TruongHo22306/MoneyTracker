import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/widgets/app_segment_label.dart';

import '../../../core/backup/backup_service.dart';
import '../../../core/database/app_database.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../categories/screens/category_management_screen.dart';

class SettingsScreen extends StatefulWidget {
  final AppSettingsController settingsController;
  final VoidCallback onDataChanged;

  const SettingsScreen({
    super.key,
    required this.settingsController,
    required this.onDataChanged,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool isExporting = false;
  bool isImporting = false;
  bool isResetting = false;

  Future<void> openCategoryManagementScreen() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const CategoryManagementScreen()));

    if (!mounted) {
      return;
    }

    widget.onDataChanged();
  }

  Future<void> exportBackup() async {
    if (isExporting) {
      return;
    }

    try {
      setState(() {
        isExporting = true;
      });

      final file = await BackupService.instance.exportBackup();

      if (!mounted) {
        return;
      }

      showBackupExportedDialog(file);
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể export backup');
    } finally {
      if (mounted) {
        setState(() {
          isExporting = false;
        });
      }
    }
  }

  Future<void> importBackup() async {
    if (isImporting) {
      return;
    }

    final confirmed = await confirmDangerAction(
      title: 'Import backup?',
      message:
          'Import backup sẽ thay thế toàn bộ dữ liệu hiện tại bằng dữ liệu trong file JSON. Nên export backup hiện tại trước khi import.',
      confirmText: 'Import',
    );

    if (!confirmed) {
      return;
    }

    try {
      setState(() {
        isImporting = true;
      });

      final filePath = await BackupService.instance.pickBackupFilePath();

      if (filePath == null) {
        return;
      }

      await BackupService.instance.importBackupFromFile(filePath);

      widget.onDataChanged();

      if (!mounted) {
        return;
      }

      showMessage('Import backup thành công');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể import backup. File có thể không đúng định dạng.');
    } finally {
      if (mounted) {
        setState(() {
          isImporting = false;
        });
      }
    }
  }

  Future<void> resetAllData() async {
    if (isResetting) {
      return;
    }

    final confirmed = await confirmDangerAction(
      title: 'Reset toàn bộ dữ liệu?',
      message:
          'Thao tác này sẽ xóa toàn bộ giao dịch, mục tiêu tiết kiệm và sổ nợ. Danh mục mặc định sẽ được tạo lại. Không thể hoàn tác.',
      confirmText: 'Reset',
    );

    if (!confirmed) {
      return;
    }

    try {
      setState(() {
        isResetting = true;
      });

      await AppDatabase.instance.resetAllData();

      widget.onDataChanged();

      if (!mounted) {
        return;
      }

      showMessage('Đã reset dữ liệu');
    } catch (error) {
      if (!mounted) {
        return;
      }

      showMessage('Không thể reset dữ liệu');
    } finally {
      if (mounted) {
        setState(() {
          isResetting = false;
        });
      }
    }
  }

  Future<bool> confirmDangerAction({
    required String title,
    required String message,
    required String confirmText,
  }) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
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
              child: Text(confirmText),
            ),
          ],
        );
      },
    );

    return result == true;
  }

  void showBackupExportedDialog(File file) {
    showDialog<void>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Export backup thành công'),
          content: SelectableText(
            'File backup đã được lưu tại:\n\n${file.path}',
          ),
          actions: [
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final settingsController = widget.settingsController;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        buildThemeCard(settingsController),

        const SizedBox(height: 16),

        buildCategoryCard(),

        const SizedBox(height: 16),

        buildBackupCard(),

        const SizedBox(height: 16),

        buildDangerZoneCard(),
      ],
    );
  }

  Widget buildThemeCard(AppSettingsController settingsController) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildSectionHeader(
              icon: Icons.dark_mode_outlined,
              title: 'Giao diện',
            ),

            const SizedBox(height: 12),

            SegmentedButton<ThemeMode>(
              segments: const [
                ButtonSegment(
                  value: ThemeMode.system,
                  label: AppSegmentLabel('Hệ thống'),
                  icon: Icon(Icons.settings_suggest_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  label: AppSegmentLabel('Sáng'),
                  icon: Icon(Icons.light_mode_outlined),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  label: AppSegmentLabel('Tối'),
                  icon: Icon(Icons.dark_mode_outlined),
                ),
              ],
              selected: {settingsController.themeMode},
              showSelectedIcon: false,
              onSelectionChanged: (value) {
                settingsController.updateThemeMode(value.first);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget buildCategoryCard() {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.category_outlined)),
        title: const Text('Quản lý danh mục'),
        subtitle: const Text('Thêm, sửa, xóa danh mục thu/chi'),
        trailing: const Icon(Icons.chevron_right),
        onTap: openCategoryManagementScreen,
      ),
    );
  }

  Widget buildBackupCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildSectionHeader(
              icon: Icons.backup_outlined,
              title: 'Backup dữ liệu',
            ),

            const SizedBox(height: 12),

            const Text(
              'Export dữ liệu ra file JSON để lưu trữ. Import sẽ thay thế dữ liệu hiện tại bằng dữ liệu trong file backup.',
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: isExporting ? null : exportBackup,
                    icon: isExporting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.file_upload_outlined),
                    label: Text(isExporting ? 'Đang export...' : 'Export'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    onPressed: isImporting ? null : importBackup,
                    icon: isImporting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.file_download_outlined),
                    label: Text(isImporting ? 'Đang import...' : 'Import'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDangerZoneCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            buildSectionHeader(
              icon: Icons.warning_amber_outlined,
              title: 'Vùng nguy hiểm',
            ),

            const SizedBox(height: 12),

            const Text(
              'Reset sẽ xóa toàn bộ dữ liệu hiện tại. Hãy export backup trước khi thực hiện.',
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: isResetting ? null : resetAllData,
                icon: isResetting
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_forever_outlined),
                label: Text(
                  isResetting ? 'Đang reset...' : 'Reset toàn bộ dữ liệu',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildSectionHeader({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
