enum MockScenario { normal, networkError, timeout, serverError }

enum FailureKind { credentials, network, server, storage, unexpected }

class AuthFailure implements Exception {
  const AuthFailure(this.kind, this.message);

  final FailureKind kind;
  final String message;
}

class AuthSession {
  const AuthSession({required this.email, required this.name});

  final String email;
  final String name;
}

abstract interface class TokenStore {
  Future<void> write(String token);
  Future<void> clear();
}

abstract interface class AuthRepository {
  Future<AuthSession> login(
    String email,
    String password,
    MockScenario scenario,
  );
  Future<void> logout();
}

class LoginValidation {
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    if (!RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(email)) {
      return 'Enter a valid email address';
    }
    return null;
  }

  static String? password(String? value) {
    if ((value ?? '').length < 8) {
      return 'Password must be at least 8 characters';
    }
    return null;
  }
}
