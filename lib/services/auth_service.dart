import 'package:flutter/foundation.dart';

import 'session_service.dart';

/// Auth/session yang sangat sederhana (demo).
///
/// Versi sekarang: masih demo (akun didaftarkan hanya saat app dibuka),
/// tapi **status logged-in** dipersist agar tetap masuk saat restart.
class AuthService {
  static final ValueNotifier<bool> loggedIn = ValueNotifier<bool>(false);
  static final ValueNotifier<String?> username = ValueNotifier<String?>(null);

  // Demo: akun default
  static const _demoUsername = 'admin';
  static const _demoPassword = 'admin';

  // Demo in-memory: akun yang didaftarkan selama aplikasi dibuka
  static final Map<String, String> _registeredAccounts = {
    _demoUsername: _demoPassword,
  };

  final _session = SessionService();

  Future<bool> login({
    required String username,
    required String password,
  }) async {
    final stored = _registeredAccounts[username];
    final ok = stored != null && stored == password;
    if (!ok) return false;

    AuthService.username.value = username;
    AuthService.loggedIn.value = true;

    await _session.saveSession(
      loggedIn: true,
      username: username,
    );

    return true;
  }

  /// Daftar akun (demo, in-memory).
  /// Return false jika username sudah ada.
  Future<bool> register({
    required String username,
    required String password,
  }) async {
    final u = username.trim();
    if (u.isEmpty) return false;

    if (_registeredAccounts.containsKey(u)) {
      return false;
    }

    _registeredAccounts[u] = password;
    return true;
  }

  /// Logout: kosongkan state + hapus session.
  Future<void> logout() async {
    AuthService.username.value = null;
    AuthService.loggedIn.value = false;
    await _session.saveSession(
      loggedIn: false,
      username: null,
    );
  }

  Future<void> restore() async {
    await _session.restoreSession();
  }


  bool get isLoggedIn => loggedIn.value;

  String? get currentUsername => username.value;
}




