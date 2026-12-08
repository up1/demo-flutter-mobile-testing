import 'package:demo_app/auth/data/login_repository.dart';
import 'package:demo_app/auth/data/mock_login_api.dart';
import 'package:demo_app/auth/presentation/login_controller.dart';
import 'package:demo_app/app.dart';
import 'package:demo_app/shared/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'auth_test.dart' show MemoryTokenStore;

void main() {
  test('headings retain accessible colors in both themes', () {
    for (final theme in [AppTheme.light, AppTheme.dark]) {
      for (final style in [
        theme.textTheme.headlineLarge,
        theme.textTheme.headlineMedium,
        theme.textTheme.titleLarge,
      ]) {
        final foreground = style?.color;
        expect(foreground, isNotNull);
        if (foreground == null) continue;
        final first = foreground.computeLuminance() + .05;
        final second = theme.colorScheme.surface.computeLuminance() + .05;
        final contrast = first > second ? first / second : second / first;
        expect(contrast, greaterThanOrEqualTo(4.5));
      }
    }
  });

  late LoginController auth;
  late MemoryTokenStore store;

  setUp(() {
    store = MemoryTokenStore();
    auth = LoginController(
      LoginRepository(
        api: MockLoginApi(delay: Duration.zero),
        tokenStore: store,
      ),
    );
  });

  tearDown(() => auth.dispose());

  Future<void> openLogin(WidgetTester tester) async {
    await tester.pumpWidget(ModenApp(controller: auth));
    await tester.ensureVisible(find.text('Continue to sign in'));
    await tester.tap(find.text('Continue to sign in'));
    await tester.pumpAndSettle();
  }

  testWidgets('welcome, validation, password visibility and failed login', (
    tester,
  ) async {
    await openLogin(tester);
    await tester.enterText(find.byKey(const Key('email')), 'invalid');
    await tester.enterText(find.byKey(const Key('password')), 'short');
    await tester.ensureVisible(find.byKey(const Key('sign-in')));
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address'), findsOneWidget);
    expect(find.text('Password must be at least 8 characters'), findsOneWidget);
    await tester.tap(find.byTooltip('Show password'));
    await tester.pump();
    expect(find.byTooltip('Hide password'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('email')), 'maya@moden.app');
    await tester.enterText(find.byKey(const Key('password')), 'incorrect');
    await tester.ensureVisible(find.byKey(const Key('sign-in')));
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Invalid email or password'), findsOneWidget);
    expect(store.token, isNull);
  });

  testWidgets('login, approval, timer, navigation and secure sign-out', (
    tester,
  ) async {
    await openLogin(tester);
    await tester.tap(find.byKey(const Key('sign-in')));
    await tester.pumpAndSettle();
    expect(find.text('Good morning, Maya'), findsOneWidget);
    expect(store.token, isNotNull);
    await tester.tap(find.text('Start focus'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('Pause'), findsOneWidget);
    await tester.tap(find.byTooltip('Reset focus timer'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('Approve invoice'),
      180,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Approve invoice'));
    await tester.pump();
    expect(find.text('Approved'), findsWidgets);
    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();
    expect(find.text('Atlas Website'), findsOneWidget);
    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    expect(find.text('1 pending'), findsOneWidget);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sign-in')), findsOneWidget);
    expect(store.token, isNull);
  });

  for (final brightness in Brightness.values) {
    testWidgets('small screen and large text fit in $brightness', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.platformDispatcher.clearAllTestValues);
      await openLogin(tester);
      await tester.ensureVisible(find.byKey(const Key('sign-in')));
      await tester.tap(find.byKey(const Key('sign-in')));
      await tester.pumpAndSettle();
      expect(find.text('Good morning, Maya'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }
}
