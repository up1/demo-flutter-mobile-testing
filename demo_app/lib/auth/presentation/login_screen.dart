import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../shared/widgets.dart';
import '../domain/auth_repository.dart';
import 'login_controller.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final LoginController auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController(text: 'maya@moden.app');
  final _password = TextEditingController(text: 'moden2026');
  bool _obscure = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    await widget.auth.login(_email.text, _password.text);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.auth,
    builder: (context, _) => AuthLayout(
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton.filledTonal(
            tooltip: 'Back to welcome',
            onPressed: widget.auth.loading ? null : () => context.go('/'),
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(width: 16),
          const Flexible(
            child: Text('Moden Account', textAlign: TextAlign.end),
          ),
        ],
      ),
      content: Form(
        key: _form,
        child: AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const _LoginHeading(),
              if (widget.auth.error case final message?) ...[
                const SizedBox(height: 20),
                ErrorNotice(message),
              ],
              const SizedBox(height: 28),
              TextFormField(
                key: const Key('email'),
                controller: _email,
                enabled: !widget.auth.loading,
                decoration: const InputDecoration(
                  labelText: 'Email address',
                  prefixIcon: Icon(Icons.mail_outline),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autofillHints: const [AutofillHints.email],
                autocorrect: false,
                validator: LoginValidation.email,
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
              const SizedBox(height: 20),
              TextFormField(
                key: const Key('password'),
                controller: _password,
                enabled: !widget.auth.loading,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Password',
                  prefixIcon: const Icon(Icons.lock_outline),
                  suffixIcon: IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                    ),
                  ),
                ),
                autofillHints: const [AutofillHints.password],
                autocorrect: false,
                enableSuggestions: false,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                validator: LoginValidation.password,
                autovalidateMode: AutovalidateMode.onUserInteraction,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: widget.auth.loading
                      ? null
                      : () => showDialog<void>(
                          context: context,
                          builder: (_) => const _RecoveryDialog(),
                        ),
                  child: const Text('Forgot password?'),
                ),
              ),
              const SizedBox(height: 8),
              FilledButton(
                key: const Key('sign-in'),
                onPressed: widget.auth.loading ? null : _submit,
                child: widget.auth.loading
                    ? Semantics(
                        label: 'Signing in',
                        liveRegion: true,
                        child: const SizedBox.square(
                          dimension: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : const Text('Sign in to Moden'),
              ),
              const SizedBox(height: 24),
              _DemoControls(auth: widget.auth),
            ],
          ),
        ),
      ),
      footer: const SecurityNote(),
    ),
  );
}

class _LoginHeading extends StatelessWidget {
  const _LoginHeading();

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Sign in to Moden',
        style: Theme.of(context).textTheme.headlineLarge,
      ),
      const SizedBox(height: 8),
      Text(
        'Enter your workspace credentials to access your dashboard.',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ],
  );
}

class _DemoControls extends StatelessWidget {
  const _DemoControls({required this.auth});

  final LoginController auth;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    tilePadding: EdgeInsets.zero,
    title: Text('Demo controls', style: Theme.of(context).textTheme.bodySmall),
    children: [
      Padding(
        padding: const EdgeInsets.only(top: 8, bottom: 12),
        child: DropdownButtonFormField<MockScenario>(
          initialValue: auth.scenario,
          isExpanded: true,
          decoration: const InputDecoration(labelText: 'Mock response'),
          items: const [
            DropdownMenuItem(
              value: MockScenario.normal,
              child: Text('Check credentials'),
            ),
            DropdownMenuItem(
              value: MockScenario.networkError,
              child: Text('Network error'),
            ),
            DropdownMenuItem(
              value: MockScenario.timeout,
              child: Text('Connection timeout'),
            ),
            DropdownMenuItem(
              value: MockScenario.serverError,
              child: Text('Server error (500)'),
            ),
          ],
          onChanged: auth.loading
              ? null
              : (value) {
                  if (value != null) auth.scenario = value;
                },
        ),
      ),
    ],
  );
}

class _RecoveryDialog extends StatelessWidget {
  const _RecoveryDialog();

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Password recovery'),
    content: const Text(
      'Password recovery is not available in this offline '
      'demo. The demo account is maya@moden.app with password moden2026.',
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text('Close'),
      ),
    ],
  );
}
