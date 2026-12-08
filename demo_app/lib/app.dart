import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'auth/data/login_repository.dart';
import 'auth/data/mock_login_api.dart';
import 'auth/presentation/login_controller.dart';
import 'auth/presentation/login_screen.dart';
import 'auth/presentation/welcome_screen.dart';
import 'dashboard/presentation/dashboard_screen.dart';
import 'shared/app_theme.dart';

class ModenApp extends StatefulWidget {
  const ModenApp({super.key, this.controller});

  final LoginController? controller;

  @override
  State<ModenApp> createState() => _ModenAppState();
}

class _ModenAppState extends State<ModenApp> {
  late final LoginController _auth;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _auth =
        widget.controller ??
        LoginController(
          LoginRepository(
            api: MockLoginApi(),
            tokenStore: const SecureTokenStore(),
          ),
        );
    _router = GoRouter(
      refreshListenable: _auth,
      redirect: _redirect,
      routes: [
        GoRoute(path: '/', builder: (_, _) => const WelcomeScreen()),
        GoRoute(
          path: '/login',
          builder: (_, _) => LoginScreen(auth: _auth),
        ),
        GoRoute(
          path: '/dashboard',
          builder: (_, _) => DashboardScreen(auth: _auth),
        ),
      ],
    );
  }

  String? _redirect(BuildContext context, GoRouterState state) {
    final dashboard = state.matchedLocation == '/dashboard';
    if (_auth.session == null && dashboard) return '/login';
    if (_auth.session != null && !dashboard) return '/dashboard';
    return null;
  }

  @override
  void dispose() {
    _router.dispose();
    if (widget.controller == null) _auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Moden',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    darkTheme: AppTheme.dark,
    routerConfig: _router,
  );
}
