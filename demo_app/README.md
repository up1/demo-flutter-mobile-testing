# Moden Mobile

A Flutter iOS/Android demo implementing the welcome, sign-in, and dashboard
references in `../input/step01.html` through `step03.html`.

## Run

From this directory:

```sh
flutter pub get
dart run build_runner build
flutter test
flutter analyze
flutter run
```

Format changed Dart files with the editor's Format Document action or
`dart format lib test` before committing.

## Demo Accounts

| Email | Password |
| --- | --- |
| `maya@moden.app` | `moden2026` |
| `user@example.com` | `password123` |

The first account is prefilled to match the screen reference. Other validly
formatted credentials return the specification's 401 error. Email is trimmed
and normalized; passwords are not trimmed.

Expand **Demo controls** on sign-in to select a simulated network error,
connection timeout, or 500 response. Select **Check credentials** to retry
normally. Every request has an 850ms simulated delay to exercise loading states.

## Local-Only Authentication

- Dio uses an in-process `HttpClientAdapter`. It never opens a network socket
	or calls a backend, including for errors. Fonts are bundled for offline use.
- Successful responses match the API's `{message, token}` contract. The mock
	JWT is deliberately unsigned and must never be accepted by a real service.
	Its payload contains a mock user ID, email, and one-hour expiry.
- Tokens are written using `flutter_secure_storage` (iOS Keychain / Android
	platform secure storage) before dashboard navigation. Passwords are never
	persisted. Sign-out deletes the stored token before clearing the session.
- The app intentionally opens at welcome on every cold start. Persisted tokens
	do not restore a session, and no refresh or authenticated backend calls exist.
- Dashboard data, approvals, and timer state are local to the current session.
	Password recovery reports that it is unavailable in this offline demo.

## Structure

- `lib/auth/data/`: Dio mock adapter, generated JSON DTOs, repository
	implementation, secure token storage.
- `lib/auth/domain/`: typed repository contract, session, failures, validation.
- `lib/auth/presentation/`: welcome/login screens and `ChangeNotifier` state.
- `lib/dashboard/presentation/`: dashboard, projects, approvals, and account.
- `lib/shared/`: centralized light/dark theme, design tokens, shared widgets.
- `lib/app.dart`: dependency composition and guarded `go_router` navigation.
- `test/auth_test.dart`: validation, mock failures, secure storage lifecycle,
	duplicate submission, and sign-out failure tests.
- `test/widget_test.dart`: complete UI workflow and narrow-screen/200% text
	layout checks in both themes.

Flutter's built-in `ChangeNotifier` is used instead of GetX to follow the
instruction not to introduce third-party state-management or DI packages.
`Future` represents an asynchronous result; awaiting secure storage ensures
the app cannot navigate before the token write completes. Nullable session
state (`AuthSession?`) means a signed-out user has no authenticated session.

DTOs are generated with `json_serializable`. After changing them, run
`dart run build_runner build --delete-conflicting-outputs`; newer build_runner
versions may report that the final flag is no longer needed.

The bundled Geist and Space Grotesk fonts include their SIL Open Font Licenses
in `assets/fonts/`.
