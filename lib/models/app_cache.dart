import 'package:shared_preferences/shared_preferences.dart';

/// Stores app state on the platform specific file system.
class AppCache {
  static const _userLoggedInKey = 'userLoggedIn';

  /// Checks if a user is logged in.
  Future<bool> isUserLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_userLoggedInKey) ?? false;
  }

  /// Caches user login state.
  Future<bool> cacheUser() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.setBool(_userLoggedInKey, true);
  }

  /// Clears all cached user data.
  Future<bool> invalidate() async {
    final prefs = await SharedPreferences.getInstance();
    return await prefs.clear();
  }
}