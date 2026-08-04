import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/security/app_lock_service.dart';

class AppLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;

  const AppLockScreen({super.key, required this.onUnlocked});

  @override
  State<AppLockScreen> createState() => _AppLockScreenState();
}

class _AppLockScreenState extends State<AppLockScreen> {
  final TextEditingController pinController = TextEditingController();

  bool isChecking = false;
  bool biometricEnabled = false;
  bool canUseDeviceAuth = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadAuthOptions();
  }

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  Future<void> loadAuthOptions() async {
    await AppLockService.instance.setBiometricEnabled(false);

    if (!mounted) {
      return;
    }

    setState(() {
      biometricEnabled = false;
      canUseDeviceAuth = false;
      isChecking = false;
    });
  }

  Future<void> unlockWithPin() async {
    if (isChecking) {
      return;
    }

    final pin = pinController.text.trim();

    if (pin.length < 4) {
      setState(() {
        errorMessage = 'PIN phải có ít nhất 4 số';
      });
      return;
    }

    setState(() {
      isChecking = true;
      errorMessage = null;
    });

    final valid = await AppLockService.instance.verifyPin(pin);

    if (!mounted) {
      return;
    }

    if (valid) {
      widget.onUnlocked();
      return;
    }

    setState(() {
      isChecking = false;
      errorMessage = 'PIN không đúng';
      pinController.clear();
    });
  }

  Future<void> unlockWithDeviceAuth() async {
    if (isChecking) {
      return;
    }

    setState(() {
      isChecking = true;
      errorMessage = null;
    });

    final authenticated = await AppLockService.instance
        .authenticateWithDevice();

    if (!mounted) {
      return;
    }

    if (authenticated) {
      widget.onUnlocked();
      return;
    }

    setState(() {
      isChecking = false;
      errorMessage = 'Không thể xác thực bằng thiết bị';
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Container(
                  width: 84,
                  height: 84,
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.lock_outline,
                    size: 42,
                    color: colorScheme.onPrimaryContainer,
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'Money Tracker đã khóa',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                Text(
                  'Nhập PIN để tiếp tục xem dữ liệu tài chính của bạn.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),

                const SizedBox(height: 24),

                TextField(
                  controller: pinController,
                  obscureText: true,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.done,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(12),
                  ],
                  decoration: InputDecoration(
                    labelText: 'PIN',
                    border: const OutlineInputBorder(),
                    prefixIcon: const Icon(Icons.pin_outlined),
                    errorText: errorMessage,
                  ),
                  onSubmitted: (_) {
                    unlockWithPin();
                  },
                ),

                const SizedBox(height: 16),

                FilledButton.icon(
                  onPressed: isChecking ? null : unlockWithPin,
                  icon: isChecking
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.lock_open_outlined),
                  label: Text(isChecking ? 'Đang kiểm tra...' : 'Mở khóa'),
                ),

                if (biometricEnabled && canUseDeviceAuth) ...[
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: isChecking ? null : unlockWithDeviceAuth,
                    icon: const Icon(Icons.fingerprint),
                    label: const Text('Mở khóa bằng thiết bị'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
