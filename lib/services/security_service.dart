import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// [SecurityService] handles security-related operations for BrahmAI, including
/// hardware/biometric authentication checks, local app lock status, secure PIN storage,
/// inactivity timeout thresholds, and session activity tracking using [LocalAuthentication]
/// and [FlutterSecureStorage].
class SecurityService {
  final LocalAuthentication _auth = LocalAuthentication();
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  static const String _lockEnabledKey = 'app_lock_enabled';
  static const String _lockMethodKey = 'app_lock_method'; // 'biometric' or 'pin'
  static const String _pinKey = 'app_pin';
  static const String _thresholdKey = 'app_lock_threshold'; // minutes
  static const String _lastActiveKey = 'app_last_active';

  /// Checks if biometric authentication or device-supported fallback is available on the device
  Future<bool> isBiometricAvailable() async {
    final bool canAuthenticateWithBiometrics = await _auth.canCheckBiometrics;
    final bool canAuthenticate = canAuthenticateWithBiometrics || await _auth.isDeviceSupported();
    return canAuthenticate;
  }

  /// Prompts the user with a system-level biometric or device credential authentication dialog
  Future<bool> authenticate() async {
    try {
      return await _auth.authenticate(
        localizedReason: 'Please authenticate to access BrahmAI',
      );
    } catch (e) {
      return false;
    }
  }

  /// Persists whether the application lock feature is enabled or disabled
  Future<void> setLockEnabled(bool enabled) async {
    await _storage.write(key: _lockEnabledKey, value: enabled.toString());
  }

  /// Retrieves whether the application lock feature is currently enabled
  Future<bool> isLockEnabled() async {
    String? value = await _storage.read(key: _lockEnabledKey);
    return value == 'true';
  }

  /// Securely saves the fallback user PIN code and sets the lock method preference
  Future<void> savePin(String pin) async {
    await _storage.write(key: _pinKey, value: pin);
    await _storage.write(key: _lockMethodKey, value: 'pin');
  }

  /// Retrieves the saved fallback user PIN code from secure storage
  Future<String?> getPin() async {
    return await _storage.read(key: _pinKey);
  }

  /// Persists the inactivity threshold duration (in minutes) required before locking the app
  Future<void> setThreshold(int minutes) async {
    await _storage.write(key: _thresholdKey, value: minutes.toString());
  }

  /// Retrieves the configured inactivity threshold duration in minutes (defaults to 0 for immediate)
  Future<int> getThreshold() async {
    String? value = await _storage.read(key: _thresholdKey);
    return int.tryParse(value ?? '0') ?? 0;
  }

  /// Updates the timestamp representing the last active interaction with the application
  Future<void> updateLastActive() async {
    await _storage.write(
        key: _lastActiveKey,
        value: DateTime.now().millisecondsSinceEpoch.toString()
    );
  }

  /// Evaluates whether the application should lock based on lock status, threshold rules, and elapsed time
  Future<bool> shouldLock() async {
    bool enabled = await isLockEnabled();
    if (!enabled) return false;

    int thresholdMins = await getThreshold();
    if (thresholdMins == 0) return true; // Lock immediately on backgrounding

    String? lastActiveStr = await _storage.read(key: _lastActiveKey);
    if (lastActiveStr == null) return true;

    int lastActiveMs = int.tryParse(lastActiveStr) ?? 0;
    DateTime lastActive = DateTime.fromMillisecondsSinceEpoch(lastActiveMs);
    Duration diff = DateTime.now().difference(lastActive);

    return diff.inMinutes >= thresholdMins;
  }
}