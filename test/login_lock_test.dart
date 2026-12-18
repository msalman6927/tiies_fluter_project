import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myapp/core/app_theme.dart';
import 'package:myapp/screens/login_screen.dart';
import 'package:myapp/services/api_client.dart';
import 'package:myapp/services/auth_service.dart';

/// Fake API whose request stays "in flight" until the test completes it.
class FakeAuthService extends AuthService {
  int calls = 0;
  Completer<AuthUser> pending = Completer<AuthUser>();

  @override
  Future<AuthUser> login({required String username, required String password}) {
    calls++;
    return pending.future;
  }
}

Future<FakeAuthService> pumpLogin(WidgetTester tester) async {
  final fake = FakeAuthService();
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: LoginScreen(authService: fake),
    ),
  );
  await tester.enterText(find.byType(TextFormField).at(0), 'emilys');
  await tester.enterText(find.byType(TextFormField).at(1), 'emilyspass');
  await tester.pump();
  return fake;
}

void main() {
  testWidgets('Login sends only ONE request however many times it is pressed', (
    tester,
  ) async {
    final fake = await pumpLogin(tester);
    final button = find.byType(FilledButton);

    await tester.tap(button);
    await tester.pump();
    // Rapid extra taps while the request is running.
    await tester.tap(button, warnIfMissed: false);
    await tester.tap(button, warnIfMissed: false);
    await tester.pump();

    expect(fake.calls, 1);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNull);
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField).first).enabled,
      isFalse,
    );

    fake.pending.complete(
      const AuthUser(id: 1, username: 'emilys', fullName: 'Emily Johnson'),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Welcome, Emily Johnson!'), findsOneWidget);
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);
  });

  testWidgets('API error shows error snackbar and unlocks the button', (
    tester,
  ) async {
    final fake = await pumpLogin(tester);
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    fake.pending.completeError(
      ApiException('Invalid credentials', statusCode: 400),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Invalid credentials'), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );
  });
}
