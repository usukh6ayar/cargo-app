import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_exception.dart';
import '../data/auth_repository.dart';
import '../data/cloud_mirror.dart';
import '../models/app_user.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repo, this._prefs, {this._mirror = const NoopMirror()});
  final AuthRepository _repo;
  final SharedPreferences _prefs;
  final CloudMirror _mirror;

  // zovhon id hadgalna, nuuts ug hadgalahgui
  static const _sessionKey = 'session_user_id';

  AppUser? _user;
  bool _restoring = true;
  bool _busy = false;
  String? _error;

  AppUser? get user => _user;
  bool get restoring => _restoring;
  bool get busy => _busy;
  String? get error => _error;

  // app dahin neegdehed omnoh session-g sergeene
  Future<void> restore() async {
    final id = _prefs.getInt(_sessionKey);
    if (id != null) {
      _user = await _repo.findById(id);
      if (_user == null) await _prefs.remove(_sessionKey);
    }
    _restoring = false;
    notifyListeners();
  }

  Future<bool> login(String phone, String password) => _run(() async {
    // oor tohooromj deer burtguulsen hereglegch -> Firebase-ees avna
    if (await _repo.needsCloudLogin(phone)) {
      final name = await _mirror.fetchUserName(phone.trim(), password);
      if (name != null) {
        await _repo.saveCloudUser(name: name, phone: phone, password: password);
      }
    }
    return _repo.login(phone: phone, password: password);
  }, password);

  Future<bool> register(String name, String phone, String password) => _run(
    () => _repo.register(name: name, phone: phone, password: password),
    password,
  );

  Future<void> logout() async {
    _user = null;
    await _prefs.remove(_sessionKey);
    unawaited(_mirror.signOut());
    notifyListeners();
  }

  void clearError() {
    if (_error == null) return;
    _error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<AppUser> Function() action, String password) async {
    _busy = true;
    _error = null;
    notifyListeners();
    try {
      final u = await action();
      _user = u;
      await _prefs.setInt(_sessionKey, u.id);
      // SQLite-d amjilttai bolson daraa Firebase-d nevterne (huleehgui)
      unawaited(_mirror.signIn(u, password));
      return true;
    } on AppException catch (e) {
      _error = e.message;
      return false;
    } finally {
      _busy = false;
      notifyListeners();
    }
  }
}
