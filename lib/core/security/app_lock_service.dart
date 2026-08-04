import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AppLockService {
  AppLockService._privateConstructor();

  static final AppLockService instance = AppLockService._privateConstructor();

  static const String _lockEnabledKey = 'app_lock_enabled';
  static const String _biometricEnabledKey = 'app_lock_biometric_enabled';
  static const String _pinHashKey = 'app_lock_pin_hash';
  static const String _pinSaltKey = 'app_lock_pin_salt';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  Future<bool> isAppLockEnabled() async {
    final value = await _storage.read(key: _lockEnabledKey);
    return value == 'true';
  }

  Future<bool> isBiometricEnabled() async {
    await _storage.delete(key: _biometricEnabledKey);
    return false;
  }

  Future<void> setBiometricEnabled(bool enabled) async {
    await _storage.delete(key: _biometricEnabledKey);
  }

  Future<void> setPin(String pin) async {
    final salt = _generateSalt();
    final hash = _hashPin(pin: pin, salt: salt);

    await _storage.write(key: _pinSaltKey, value: salt);
    await _storage.write(key: _pinHashKey, value: hash);
    await _storage.write(key: _lockEnabledKey, value: 'true');
  }

  Future<bool> verifyPin(String pin) async {
    final salt = await _storage.read(key: _pinSaltKey);
    final savedHash = await _storage.read(key: _pinHashKey);

    if (salt == null || savedHash == null) {
      return false;
    }

    final inputHash = _hashPin(pin: pin, salt: salt);

    return inputHash == savedHash;
  }

  Future<void> disableAppLock() async {
    await _storage.delete(key: _lockEnabledKey);
    await _storage.delete(key: _biometricEnabledKey);
    await _storage.delete(key: _pinHashKey);
    await _storage.delete(key: _pinSaltKey);
  }

  Future<bool> canUseDeviceAuthentication() async {
    return false;
  }

  Future<bool> authenticateWithDevice() async {
    return false;
  }

  String _generateSalt() {
    final random = Random.secure();
    final bytes = List<int>.generate(32, (_) => random.nextInt(256));

    return base64UrlEncode(bytes);
  }

  String _hashPin({required String pin, required String salt}) {
    final bytes = utf8.encode('$salt:$pin');
    final digest = sha256.convert(bytes);

    return digest.toString();
  }
}
