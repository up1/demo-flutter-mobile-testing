import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../domain/auth_repository.dart';
import 'login_dto.dart';

class MockLoginApi {
  MockLoginApi({Duration delay = const Duration(milliseconds: 850)})
    : _dio = Dio(
        BaseOptions(
          baseUrl: 'https://mock.invalid',
          connectTimeout: const Duration(seconds: 5),
          receiveTimeout: const Duration(seconds: 5),
        ),
      ) {
    _dio.httpClientAdapter = _LocalAdapter(delay);
  }

  final Dio _dio;

  Future<LoginResponse> login(
    LoginRequest request,
    MockScenario scenario,
  ) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/login',
      data: request.toJson(),
      options: Options(extra: {'scenario': scenario}),
    );
    final data = response.data;
    if (data == null) throw const FormatException('Missing login response');
    return LoginResponse.fromJson(data);
  }
}

class _LocalAdapter implements HttpClientAdapter {
  _LocalAdapter(this.delay);

  final Duration delay;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    await Future<void>.delayed(delay);
    final scenario = options.extra['scenario'];
    if (scenario == MockScenario.networkError ||
        scenario == MockScenario.timeout) {
      throw DioException(
        requestOptions: options,
        type: scenario == MockScenario.timeout
            ? DioExceptionType.connectionTimeout
            : DioExceptionType.connectionError,
      );
    }
    return _respond(options, scenario);
  }

  ResponseBody _respond(RequestOptions options, Object? scenario) {
    if (scenario == MockScenario.serverError) {
      return _body(500, 'An error occurred while processing the login request');
    }
    final request = LoginRequest.fromJson(
      Map<String, dynamic>.from(options.data as Map),
    );
    final valid =
        (request.email == 'maya@moden.app' &&
            request.password == 'moden2026') ||
        (request.email == 'user@example.com' &&
            request.password == 'password123');
    if (!valid) return _body(401, 'Invalid email or password');
    return _body(200, 'Login successful', token: _token(request.email));
  }

  ResponseBody _body(int status, String message, {String? token}) {
    return ResponseBody.fromString(
      jsonEncode(LoginResponse(message: message, token: token).toJson()),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  String _token(String email) {
    final header = _encode({'alg': 'none', 'typ': 'JWT'});
    final payload = _encode({
      'sub': 'mock-user',
      'email': email,
      'exp':
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
          1000,
    });
    return '$header.$payload.';
  }

  String _encode(Map<String, Object> value) =>
      base64Url.encode(utf8.encode(jsonEncode(value))).replaceAll('=', '');

  @override
  void close({bool force = false}) {}
}
