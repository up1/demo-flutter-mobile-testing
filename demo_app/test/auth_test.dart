import 'package:demo_app/auth/data/login_repository.dart';
import 'package:demo_app/auth/data/mock_login_api.dart';
import 'package:demo_app/auth/domain/auth_repository.dart';
import 'package:demo_app/auth/presentation/login_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

class MemoryTokenStore implements TokenStore {
  String? token;
  bool fail = false;

  @override
  Future<void> write(String value) async {
    if (fail) throw PlatformException(code: 'storage_failed');
    token = value;
  }

  @override
  Future<void> clear() async {
    if (fail) throw PlatformException(code: 'storage_failed');
    token = null;
  }
}

void main() {
  late MemoryTokenStore store;
  late LoginController controller;

  setUp(() {
    store = MemoryTokenStore();
    controller = LoginController(
      LoginRepository(
        api: MockLoginApi(delay: Duration.zero),
        tokenStore: store,
      ),
    );
  });

  tearDown(() => controller.dispose());

  test('validates email and minimum password length', () {
    expect(LoginValidation.email('bad@'), isNotNull);
    expect(LoginValidation.email('a b@example.com'), isNotNull);
    expect(LoginValidation.email('user@example.com'), isNull);
    expect(LoginValidation.password('1234567'), isNotNull);
    expect(LoginValidation.password('12345678'), isNull);
  });

  test('invalid input never creates a session or token', () async {
    await controller.login('bad', 'short');
    expect(controller.error, 'Enter a valid email address');
    expect(controller.session, isNull);
    expect(store.token, isNull);
  });

  test(
    'success stores token before authenticating and logout clears it',
    () async {
      final pending = controller.login(' MAYA@moden.app ', 'moden2026');
      expect(controller.loading, isTrue);
      expect(controller.session, isNull);
      await pending;
      expect(controller.session?.email, 'maya@moden.app');
      expect(store.token?.split('.'), hasLength(3));
      expect(controller.loading, isFalse);
      await controller.logout();
      expect(store.token, isNull);
      expect(controller.session, isNull);
    },
  );

  test('API specification sample credentials also work', () async {
    await controller.login('user@example.com', 'password123');
    expect(controller.session, isNotNull);
  });

  test('incorrect credentials show 401 message', () async {
    await controller.login('maya@moden.app', 'incorrect');
    expect(controller.error, 'Invalid email or password');
    expect(store.token, isNull);
  });

  for (final scenario in MockScenario.values.skip(1)) {
    test('$scenario reports failure without authentication', () async {
      controller.scenario = scenario;
      await controller.login('maya@moden.app', 'moden2026');
      expect(controller.error, isNotNull);
      expect(controller.session, isNull);
      expect(store.token, isNull);
      expect(controller.loading, isFalse);
    });
  }

  test('storage failure blocks dashboard access', () async {
    store.fail = true;
    await controller.login('maya@moden.app', 'moden2026');
    expect(controller.error, contains('securely'));
    expect(controller.session, isNull);
  });

  test('sign-out storage failure retains authenticated session', () async {
    await controller.login('maya@moden.app', 'moden2026');
    store.fail = true;
    await controller.logout();
    expect(controller.session, isNotNull);
    expect(controller.error, contains('clear'));
  });

  test('repeated submission does not start a second request', () async {
    final pending = controller.login('maya@moden.app', 'moden2026');
    await controller.login('other@example.com', 'incorrect');
    await pending;
    expect(controller.session?.email, 'maya@moden.app');
  });
}
