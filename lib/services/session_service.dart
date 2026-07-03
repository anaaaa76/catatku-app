import 'package:shared_preferences/shared_preferences.dart';

import 'auth_service.dart';

/// Persistensi session login.
/// NOTE: proyek ini masih demo auth (password disimpan in-memory),
/// tapi setidaknya status logged-in bertahan antar restart.
class SessionService {
  static const _kLoggedIn = 'loggedIn';
  static const _kUsername = 'username';

  Future<void> saveSession({required bool loggedIn, String? username}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLoggedIn, loggedIn);
    if (username == null) {
      await prefs.remove(_kUsername);
    } else {
      await prefs.setString(_kUsername, username);
    }
  }

  Future<void> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final loggedIn = prefs.getBool(_kLoggedIn) ?? false;
    final username = prefs.getString(_kUsername);

    AuthService.loggedIn.value = loggedIn;
    AuthService.username.value = loggedIn ? username : null;
  }
}


