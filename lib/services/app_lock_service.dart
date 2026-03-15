import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// App Lock Service
/// Provides biometric and PIN authentication for securing the app
class AppLockService extends ChangeNotifier {
  static const String _keyAppLockEnabled = 'app_lock_enabled';
  static const String _keyPinCode = 'app_lock_pin';
  static const String _keyBiometricEnabled = 'biometric_enabled';
  static const String _keyAutoLockMinutes = 'auto_lock_minutes';
  static const String _keyHideAmounts = 'hide_amounts';
  static const String _keyLastUnlockTime = 'last_unlock_time';
  
  final LocalAuthentication _localAuth = LocalAuthentication();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();
  
  bool _isAppLockEnabled = false;
  bool _isBiometricEnabled = false;
  bool _hideAmounts = false;
  int _autoLockMinutes = 5;
  bool _isLocked = true;
  bool _canUseBiometric = false;
  List<BiometricType> _availableBiometrics = [];
  DateTime? _lastUnlockTime;
  
  // Getters
  bool get isAppLockEnabled => _isAppLockEnabled;
  bool get isBiometricEnabled => _isBiometricEnabled && _canUseBiometric;
  bool get hideAmounts => _hideAmounts;
  int get autoLockMinutes => _autoLockMinutes;
  bool get isLocked => _isLocked && _isAppLockEnabled;
  bool get canUseBiometric => _canUseBiometric;
  List<BiometricType> get availableBiometrics => _availableBiometrics;
  
  /// Initialize the service
  Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      _isAppLockEnabled = prefs.getBool(_keyAppLockEnabled) ?? false;
      _isBiometricEnabled = prefs.getBool(_keyBiometricEnabled) ?? false;
      _hideAmounts = prefs.getBool(_keyHideAmounts) ?? false;
      _autoLockMinutes = prefs.getInt(_keyAutoLockMinutes) ?? 5;
      
      // Check biometric availability
      try {
        _canUseBiometric = await _localAuth.canCheckBiometrics;
        if (_canUseBiometric) {
          _availableBiometrics = await _localAuth.getAvailableBiometrics();
        }
      } catch (e) {
        _canUseBiometric = false;
        debugPrint('Biometric check failed: $e');
      }
      
      // Check if should be locked based on auto-lock timer
      final lastUnlockStr = prefs.getString(_keyLastUnlockTime);
      if (lastUnlockStr != null) {
        _lastUnlockTime = DateTime.tryParse(lastUnlockStr);
        if (_lastUnlockTime != null && _isAppLockEnabled) {
          final minutesSinceUnlock = DateTime.now().difference(_lastUnlockTime!).inMinutes;
          _isLocked = minutesSinceUnlock >= _autoLockMinutes;
        }
      }
      
      notifyListeners();
    } catch (e) {
      debugPrint('AppLockService init error: $e');
    }
  }
  
  /// Check if a PIN is set
  Future<bool> hasPinSet() async {
    final pin = await _secureStorage.read(key: _keyPinCode);
    return pin != null && pin.isNotEmpty;
  }
  
  /// Set PIN code
  Future<bool> setPin(String pin) async {
    try {
      if (pin.length != 4 || !RegExp(r'^\d{4}$').hasMatch(pin)) {
        return false;
      }
      
      await _secureStorage.write(key: _keyPinCode, value: pin);
      return true;
    } catch (e) {
      debugPrint('Error setting PIN: $e');
      return false;
    }
  }
  
  /// Verify PIN code
  Future<bool> verifyPin(String pin) async {
    try {
      final storedPin = await _secureStorage.read(key: _keyPinCode);
      return storedPin == pin;
    } catch (e) {
      debugPrint('Error verifying PIN: $e');
      return false;
    }
  }
  
  /// Clear PIN code
  Future<void> clearPin() async {
    await _secureStorage.delete(key: _keyPinCode);
  }
  
  /// Enable app lock
  Future<bool> enableAppLock(String pin) async {
    try {
      final pinSet = await setPin(pin);
      if (!pinSet) return false;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyAppLockEnabled, true);
      _isAppLockEnabled = true;
      _isLocked = false; // Don't lock immediately after enabling
      _lastUnlockTime = DateTime.now();
      await prefs.setString(_keyLastUnlockTime, _lastUnlockTime!.toIso8601String());
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error enabling app lock: $e');
      return false;
    }
  }
  
  /// Disable app lock
  Future<void> disableAppLock() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyAppLockEnabled, false);
      await clearPin();
      
      _isAppLockEnabled = false;
      _isLocked = false;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error disabling app lock: $e');
    }
  }
  
  /// Enable/disable biometric authentication
  Future<void> setBiometricEnabled(bool enabled) async {
    try {
      if (enabled && !_canUseBiometric) return;
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_keyBiometricEnabled, enabled);
      _isBiometricEnabled = enabled;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting biometric: $e');
    }
  }
  
  /// Set auto-lock duration in minutes
  Future<void> setAutoLockMinutes(int minutes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt(_keyAutoLockMinutes, minutes);
      _autoLockMinutes = minutes;
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error setting auto-lock: $e');
    }
  }
  
  /// Toggle hide amounts
  Future<void> toggleHideAmounts() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _hideAmounts = !_hideAmounts;
      await prefs.setBool(_keyHideAmounts, _hideAmounts);
      
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggling hide amounts: $e');
    }
  }
  
  /// Authenticate with biometric
  Future<bool> authenticateWithBiometric() async {
    try {
      if (!_canUseBiometric || !_isBiometricEnabled) return false;
      
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Unlock Expense Tracker',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      
      if (authenticated) {
        await _recordUnlock();
      }
      
      return authenticated;
    } on PlatformException catch (e) {
      debugPrint('Biometric auth error: $e');
      return false;
    }
  }
  
  /// Authenticate with PIN
  Future<bool> authenticateWithPin(String pin) async {
    final verified = await verifyPin(pin);
    if (verified) {
      await _recordUnlock();
    }
    return verified;
  }
  
  /// Record successful unlock
  Future<void> _recordUnlock() async {
    _isLocked = false;
    _lastUnlockTime = DateTime.now();
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyLastUnlockTime, _lastUnlockTime!.toIso8601String());
    
    notifyListeners();
  }
  
  /// Lock the app
  void lock() {
    if (_isAppLockEnabled) {
      _isLocked = true;
      notifyListeners();
    }
  }
  
  /// Check if should auto-lock (call on app resume)
  Future<void> checkAutoLock() async {
    if (!_isAppLockEnabled) return;
    
    if (_lastUnlockTime != null) {
      final minutesSinceUnlock = DateTime.now().difference(_lastUnlockTime!).inMinutes;
      if (minutesSinceUnlock >= _autoLockMinutes) {
        _isLocked = true;
        notifyListeners();
      }
    } else {
      _isLocked = true;
      notifyListeners();
    }
  }
  
  /// Format amount for display (respects hide amounts setting)
  String formatAmount(double amount, {bool forceShow = false}) {
    if (_hideAmounts && !forceShow) {
      return '••••••';
    }
    
    if (amount >= 100000) {
      return '₹${(amount / 100000).toStringAsFixed(1)}L';
    } else if (amount >= 1000) {
      return '₹${(amount / 1000).toStringAsFixed(1)}K';
    }
    return '₹${amount.toStringAsFixed(amount % 1 == 0 ? 0 : 2)}';
  }
  
  /// Get biometric type display name
  String getBiometricTypeName() {
    if (_availableBiometrics.contains(BiometricType.face)) {
      return 'Face ID';
    } else if (_availableBiometrics.contains(BiometricType.fingerprint)) {
      return 'Fingerprint';
    } else if (_availableBiometrics.contains(BiometricType.iris)) {
      return 'Iris';
    }
    return 'Biometric';
  }
}
