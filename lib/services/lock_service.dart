import 'package:shared_preferences/shared_preferences.dart';

class LockService {
  static const String _lockKey = 'fingerprint_lock_enabled';

  /// Check if the user has enabled fingerprint lock
  static Future<bool> isLockEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_lockKey) ?? false;
  }

  /// Enable fingerprint lock
  static Future<void> enableLock() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lockKey, true);
  }

  /// Disable fingerprint lock
  static Future<void> disableLock() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_lockKey, false);
  }
}
