import 'dart:io';

import 'package:flutter/material.dart';

import '../../../core/widgets/app_segment_label.dart';

import '../../../core/backup/backup_service.dart';
import '../../../core/database/app_database.dart';
import '../../../core/settings/app_settings_controller.dart';
import '../../categories/screens/category_management_screen.dart';
import '../../security/screens/set_app_lock_pin_screen.dart';

import '../../../core/security/app_lock_service.dart';
import '../../../core/widgets/app_confirm_dialog.dart';

//privacy policy
import '../../legal/screens/privacy_policy_screen.dart';

//hướng dẫn sử dụng
import '../../help/screens/user_guide_screen.dart';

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

  bool isSecurityLoading = true;
  bool isAppLockEnabled = false;
  bool isBiometricEnabled = false;
  bool canUseDeviceAuth = false;

  @override
  void initState() {
    super.initState();
    loadSecuritySettings();
  }

  Future<void> loadSecuritySettings() async {
    if (mounted) {
      setState(() {
        isSecurityLoading = true;
      });
    }

    try {
      final lockEnabled = await AppLockService.instance.isAppLockEnabled();
      final biometricEnabled = await AppLockService.instance
          .isBiometricEnabled();

      if (!mounted) {
        return;
      }

      setState(() {
        isAppLockEnabled = lockEnabled;
        isBiometricEnabled = lockEnabled && biometricEnabled;
        isSecurityLoading = false;
      });

      final canUseAuth = await AppLockService.instance
          .canUseDeviceAuthentication();

      if (!mounted) {
        return;
      }

      setState(() {
        canUseDeviceAuth = canUseAuth;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        canUseDeviceAuth = false;
        isSecurityLoading = false;
      });
    }
  }

  Future<void> openSetPinScreen() async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const SetAppLockPinScreen()),
    );

    if (saved != true) {
      return;
    }

    await loadSecuritySettings();

    if (!mounted) {
      return;
    }

    showMessage('Đã bật khóa app');
  }

  Future<void> disableAppLock() async {
    final confirmed = await AppConfirmDialog.show(
      context: context,
      title: 'Tắt khóa app?',
      message:
          'Sau khi tắt, app sẽ không yêu cầu PIN khi mở. Dữ liệu tài chính vẫn được lưu trên máy nhưng không còn lớp khóa trong app.',
      confirmText: 'Tắt khóa',
      isDanger: true,
    );

    if (!confirmed) {
      return;
    }

    await AppLockService.instance.disableAppLock();
    await loadSecuritySettings();

    if (!mounted) {
      return;
    }

    showMessage('Đã tắt khóa app');
  }

  Future<void> toggleBiometric(bool value) async {
    if (!isAppLockEnabled) {
      showMessage('Hãy đặt PIN trước khi bật mở khóa bằng thiết bị');
      return;
    }

    if (value && !canUseDeviceAuth) {
      showMessage(
        'Thiết bị hiện không hỗ trợ xác thực bằng biometrics/PIN hệ thống',
      );
      return;
    }

    await AppLockService.instance.setBiometricEnabled(value);
    await loadSecuritySettings();

    if (!mounted) {
      return;
    }

    showMessage(
      value ? 'Đã bật mở khóa bằng thiết bị' : 'Đã tắt mở khóa bằng thiết bị',
    );
  }

  Future<void> openPrivacyPolicyScreen() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()));
  }

  Future<void> openUserGuideScreen() async {
    await Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const UserGuideScreen()));
  }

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

        buildSecurityCard(),

        const SizedBox(height: 16),

        buildCategoryCard(),

        const SizedBox(height: 16),

        buildBackupCard(),

        const SizedBox(height: 16),

        buildHelpCard(),

        const SizedBox(height: 16),

        buildLegalCard(),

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

  Widget buildSecurityCard() {
    final colorScheme = Theme.of(context).colorScheme;
    final titleStyle = TextStyle(
      color: colorScheme.onSurface,
      fontWeight: FontWeight.w700,
    );
    final subtitleStyle = TextStyle(color: colorScheme.onSurfaceVariant);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            buildSectionHeader(icon: Icons.lock_outline, title: 'Bảo mật'),

            if (isSecurityLoading) ...[
              const SizedBox(height: 12),
              LinearProgressIndicator(
                minHeight: 3,
                borderRadius: BorderRadius.circular(999),
              ),
              const SizedBox(height: 8),
              Text('Đang kiểm tra trạng thái bảo mật...', style: subtitleStyle),
            ],

            const SizedBox(height: 12),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: colorScheme.primaryContainer,
                foregroundColor: colorScheme.onPrimaryContainer,
                child: Icon(
                  isAppLockEnabled
                      ? Icons.lock_outline
                      : Icons.lock_open_outlined,
                ),
              ),
              title: Text(
                isAppLockEnabled ? 'Khóa app đang bật' : 'Khóa app đang tắt',
                style: titleStyle,
              ),
              subtitle: Text(
                'Yêu cầu PIN khi mở Money Tracker',
                style: subtitleStyle,
              ),
              trailing: SizedBox(
                width: 86,
                child: isAppLockEnabled
                    ? OutlinedButton(
                        onPressed: isSecurityLoading ? null : disableAppLock,
                        child: const Text('Tắt'),
                      )
                    : FilledButton(
                        onPressed: isSecurityLoading ? null : openSetPinScreen,
                        child: const Text('Bật'),
                      ),
              ),
            ),

            const Divider(height: 24),

            SwitchListTile(
              value: isBiometricEnabled,
              onChanged: isAppLockEnabled && !isSecurityLoading
                  ? toggleBiometric
                  : null,
              contentPadding: EdgeInsets.zero,
              secondary: Icon(
                Icons.fingerprint,
                color: isAppLockEnabled
                    ? colorScheme.primary
                    : colorScheme.onSurfaceVariant,
              ),
              title: Text('Mở khóa bằng thiết bị', style: titleStyle),
              subtitle: Text(
                canUseDeviceAuth
                    ? 'Dùng vân tay/Face ID/PIN hệ thống nếu thiết bị hỗ trợ'
                    : 'Thiết bị hiện chưa hỗ trợ hoặc chưa cấu hình',
                style: subtitleStyle,
              ),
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

  Widget buildHelpCard() {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.menu_book_outlined)),
        title: const Text('Hướng dẫn sử dụng'),
        subtitle: const Text('Xem cách dùng các chức năng chính của app'),
        trailing: const Icon(Icons.chevron_right),
        onTap: openUserGuideScreen,
      ),
    );
  }

  Widget buildLegalCard() {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(child: Icon(Icons.privacy_tip_outlined)),
        title: const Text('Privacy Policy'),
        subtitle: const Text('Xem cách app lưu và xử lý dữ liệu'),
        trailing: const Icon(Icons.chevron_right),
        onTap: openPrivacyPolicyScreen,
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
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, color: colorScheme.onSurface),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
