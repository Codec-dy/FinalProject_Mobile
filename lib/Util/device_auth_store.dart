import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class DeviceAuthStore {
  DeviceAuthStore._();

  static const FlutterSecureStorage _storage = FlutterSecureStorage();
  static const String _refreshTokenKey = 'refresh_token';
  static const String _pinKey = 'device_pin';
  static const String _failedAttemptsKey = 'pin_failed_attempts';
  static const String _lockUntilKey = 'pin_lock_until';

  static Future<String?> readRefreshToken() =>
      _storage.read(key: _refreshTokenKey);

  static Future<void> saveRefreshToken(String refreshToken) =>
      _storage.write(key: _refreshTokenKey, value: refreshToken);

  static Future<bool> hasPin() async =>
      await _storage.read(key: _pinKey) != null;

  static Future<void> savePinAndSession({
    required String pin,
    required String refreshToken,
  }) async {
    await _storage.write(key: _pinKey, value: pin);
    await saveRefreshToken(refreshToken);
    await _storage.delete(key: _failedAttemptsKey);
    await _storage.delete(key: _lockUntilKey);
  }

  static Future<Duration?> pinLockRemaining() async {
    final lockUntil = await _storage.read(key: _lockUntilKey);
    if (lockUntil == null) return null;

    final remaining = DateTime.parse(lockUntil).difference(DateTime.now());
    if (remaining <= Duration.zero) {
      await _storage.delete(key: _lockUntilKey);
      return null;
    }
    return remaining;
  }

  static Future<bool> verifyPin(String pin) async {
    final expectedPin = await _storage.read(key: _pinKey);
    final isValid =
        expectedPin != null && _constantTimeEquals(pin, expectedPin);
    if (isValid) {
      await _storage.delete(key: _failedAttemptsKey);
      await _storage.delete(key: _lockUntilKey);
    } else {
      await _recordFailedAttempt();
    }
    return isValid;
  }

  static Future<void> _recordFailedAttempt() async {
    final attempts =
        int.tryParse(await _storage.read(key: _failedAttemptsKey) ?? '') ?? 0;
    final nextAttempts = attempts + 1;
    await _storage.write(
      key: _failedAttemptsKey,
      value: nextAttempts.toString(),
    );

    if (nextAttempts >= 5) {
      final lockSeconds = min(900, 30 * (1 << min(nextAttempts - 5, 5)));
      await _storage.write(
        key: _lockUntilKey,
        value: DateTime.now()
            .add(Duration(seconds: lockSeconds))
            .toIso8601String(),
      );
    }
  }

  static bool _constantTimeEquals(String first, String second) {
    if (first.length != second.length) return false;
    var difference = 0;
    for (var index = 0; index < first.length; index++) {
      difference |= first.codeUnitAt(index) ^ second.codeUnitAt(index);
    }
    return difference == 0;
  }

  static Future<void> clearSession() async {
    await _storage.delete(key: _refreshTokenKey);
  }

  static Future<void> clearPin() async {
    await _storage.delete(key: _pinKey);
    await _storage.delete(key: _failedAttemptsKey);
    await _storage.delete(key: _lockUntilKey);
  }

  static Future<void> clearAll() async {
    await clearSession();
    await clearPin();
  }
}
