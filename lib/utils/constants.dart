import 'package:shared_preferences/shared_preferences.dart';

/// Application constants
class AppConstants {
  // Original Admin authentication key (Default)
  static const String defaultAdminKey = "STUDENT@2026";
  static const String _prefKey = "admin_key";

  // Get the current admin key
  static Future<String> getAdminKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_prefKey) ?? defaultAdminKey;
  }

  // Update the admin key
  static Future<void> updateAdminKey(String newKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefKey, newKey);
  }

  /// Deprecated: Use [getAdminKey] instead for centralized logic.
  /// This remains for transition purposes but should be phased out.
  static const String adminKey = defaultAdminKey;

  // Prevent instantiation
  AppConstants._();
}
