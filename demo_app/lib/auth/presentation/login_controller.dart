import 'package:flutter/foundation.dart';

import '../domain/auth_repository.dart';

class LoginController extends ChangeNotifier {
  LoginController(this.repository);

  final AuthRepository repository;
  AuthSession? session;
  bool loading = false;
  String? error;
  MockScenario scenario = MockScenario.normal;

  Future<void> login(String email, String password) async {
    if (loading) return;
    final invalid =
        LoginValidation.email(email) ?? LoginValidation.password(password);
    if (invalid != null) {
      error = invalid;
      notifyListeners();
      return;
    }
    await _performLogin(email.trim().toLowerCase(), password);
  }

  Future<void> _performLogin(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      session = await repository.login(email, password, scenario);
    } on AuthFailure catch (failure) {
      error = failure.message;
    } catch (_) {
      error = 'Something went wrong. Please try again.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      await repository.logout();
      session = null;
    } on AuthFailure catch (failure) {
      error = failure.message;
    } catch (_) {
      error = 'Could not sign out. Please try again.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}
