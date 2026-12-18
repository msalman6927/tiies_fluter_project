import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myapp/core/app_theme.dart';
import 'package:myapp/screens/signup_screen.dart';
import 'package:myapp/services/api_client.dart';
import 'package:myapp/services/auth_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FakeApiClient extends ApiClient {
  Map<String, dynamic>? sent;

  @override
  Future<Map<String, dynamic>> post(
    String path,
    Map<String, dynamic> body,
  ) async {
    sent = body;
    return {'id': 209};
  }
}

void main() {
  late FakeApiClient api;

  Future<void> pumpSignup(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    api = FakeApiClient();
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 2.625;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: SignupScreen(authService: AuthService(client: api)),
      ),
    );
  }

  Future<void> submit(WidgetTester tester) async {
    final button = find.widgetWithText(FilledButton, 'Sign up');
    await tester.ensureVisible(button);
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
  }

  Future<void> fill(
    WidgetTester tester, {
    String email = 'new@example.com',
    String confirm = 'Demo1234',
  }) async {
    final values = [email, 'Ali Khan', 'alikhan', 'Demo1234', confirm];
    for (var i = 0; i < values.length; i++) {
      await tester.enterText(find.byType(TextFormField).at(i), values[i]);
    }
    await tester.pump();
  }

  testWidgets('empty form shows inline errors', (tester) async {
    await pumpSignup(tester);
    await submit(tester);
    expect(find.text('Enter your email address.'), findsOneWidget);
    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(find.text('Choose a username.'), findsOneWidget);
    expect(find.text('Create a password.'), findsOneWidget);
    expect(find.text('Confirm your password.'), findsOneWidget);
    expect(api.sent, isNull);
  });

  testWidgets('password mismatch is reported', (tester) async {
    await pumpSignup(tester);
    await fill(tester, confirm: 'Other1234');
    await submit(tester);
    expect(find.text("Passwords don't match."), findsOneWidget);
    expect(api.sent, isNull);
  });

  testWidgets('hardcoded email shows "User already exists"', (tester) async {
    await pumpSignup(tester);
    await fill(tester, email: 'Test@Gmail.com');
    await submit(tester);
    expect(find.text('User already exists'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(api.sent, isNull);
  });

  testWidgets('valid form shows the success dialog', (tester) async {
    await pumpSignup(tester);
    await fill(tester);
    await submit(tester);
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(api.sent, isNot(contains('password')));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('Next on Password moves to Confirm password', (tester) async {
    await pumpSignup(tester);
    final password = find.byType(TextFormField).at(3);
    await tester.ensureVisible(password);
    await tester.enterText(password, 'Demo1234');
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final confirm = tester.widget<EditableText>(
      find.descendant(
        of: find.byType(TextFormField).at(4),
        matching: find.byType(EditableText),
      ),
    );
    expect(confirm.focusNode.hasFocus, isTrue);
  });
}
