import 'package:flutter/widgets.dart';
import 'app_cache.dart';

/// Mock authentication service for HeadHunter app
class HeadHunterAuth extends ChangeNotifier {
  bool _loggedIn = false;

  final _appCache = AppCache();

  Future<bool> get loggedIn => _appCache.isUserLoggedIn();

  /// Signs out the current user
  Future<void> signOut() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _loggedIn = false;
    await _appCache.invalidate();
    notifyListeners();
  }

  /// Signs in a user
  Future<bool> signIn(String username, String password) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    _loggedIn = true;
    await _appCache.cacheUser();
    notifyListeners();
    return _loggedIn;
  }
}

class Credentials {
  final String username;
  final String password;

  Credentials({required this.username, required this.password});
}