import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/security/app_lock_service.dart';

class SetAppLockPinScreen extends StatefulWidget {
  const SetAppLockPinScreen({super.key});

  @override
  State<SetAppLockPinScreen> createState() => _SetAppLockPinScreenState();
}

class _SetAppLockPinScreenState extends State<SetAppLockPinScreen> {
  final TextEditingController pinController = TextEditingController();
  final TextEditingController confirmPinController = TextEditingController();

  bool isSaving = false;
  String? errorMessage;

  @override
  void dispose() {
    pinController.dispose();
    confirmPinController.dispose();
    super.dispose();
  }

  Future<void> savePin() async {
    if (isSaving) {
      return;
    }

    final pin = pinController.text.trim();
    final confirmPin = confirmPinController.text.trim();

    if (pin.length < 4) {
      setState(() {
        errorMessage = 'PIN phải có ít nhất 4 số';
      });
      return;
    }

    if (pin != confirmPin) {
      setState(() {
        errorMessage = 'PIN xác nhận không khớp';
      });
      return;
    }

    try {
      setState(() {
        isSaving = true;
        errorMessage = null;
      });

      await AppLockService.instance.setPin(pin);

      if (!mounted) {
        return;
      }

      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) {
        return;
      }

      setState(() {
        isSaving = false;
        errorMessage = 'Không thể lưu PIN';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Đặt mã khóa')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.info_outline),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'PIN dùng để khóa app trên thiết bị này. Không dùng PIN quá dễ đoán như 0000 hoặc 1234.',
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: pinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            decoration: InputDecoration(
              labelText: 'PIN mới',
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.pin_outlined),
              errorText: errorMessage,
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: confirmPinController,
            obscureText: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(12),
            ],
            decoration: const InputDecoration(
              labelText: 'Nhập lại PIN',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.verified_user_outlined),
            ),
          ),

          const SizedBox(height: 24),

          FilledButton.icon(
            onPressed: isSaving ? null : savePin,
            icon: isSaving
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.save),
            label: Text(isSaving ? 'Đang lưu...' : 'Lưu mã khóa'),
          ),
        ],
      ),
    );
  }
}
