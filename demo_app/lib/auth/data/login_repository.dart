import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/auth_repository.dart';
import 'login_dto.dart';
import 'mock_login_api.dart';

class SecureTokenStore implements TokenStore {
  const SecureTokenStore();

  static const _storage = FlutterSecureStorage();
  static const _key = 'moden_auth_token';

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}

class LoginRepository implements AuthRepository {
  LoginRepository({required this.api, required this.tokenStore});

  final MockLoginApi api;
  final TokenStore tokenStore;

  @override
  Future<AuthSession> login(
    String email,
    String password,
    MockScenario scenario,
  ) async {
    try {
      final response = await api.login(
        LoginRequest(email: email, password: password),
        scenario,
      );
      final token = response.token;
      if (token == null || token.isEmpty) {
        throw const FormatException('Missing token');
      }
      await tokenStore.write(token);
      return AuthSession(email: email, name: 'Maya');
    } on DioException catch (error) {
      throw _mapFailure(error);
    } on PlatformException {
      throw const AuthFailure(
        FailureKind.storage,
        'Could not save your session securely. Try again.',
      );
    }
  }

  AuthFailure _mapFailure(DioException error) {
    return switch (error.type) {
      DioExceptionType.connectionError ||
      DioExceptionType.connectionTimeout ||
      DioExceptionType.receiveTimeout ||
      DioExceptionType.sendTimeout => const AuthFailure(
        FailureKind.network,
        'Unable to connect. Check your connection and try again.',
      ),
      _ when error.response?.statusCode == 401 => const AuthFailure(
        FailureKind.credentials,
        'Invalid email or password',
      ),
      _ => const AuthFailure(
        FailureKind.server,
        'An error occurred while processing the login request. Try again.',
      ),
    };
  }

  @override
  Future<void> logout() async {
    try {
      await tokenStore.clear();
    } on PlatformException {
      throw const AuthFailure(
        FailureKind.storage,
        'Could not clear your session. Try again.',
      );
    }
  }
}
