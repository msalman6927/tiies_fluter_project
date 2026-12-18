import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myapp/main.dart';

void main() {
  testWidgets('Login shows, validates and navigates to sign up', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    expect(find.text('Log in'), findsOneWidget);

    // Login button is disabled while fields are empty.
    final button = find.widgetWithText(FilledButton, 'Log in');
    expect(tester.widget<FilledButton>(button).onPressed, isNull);

    await tester.enterText(find.byType(TextFormField).at(0), 'bad@mail');
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.pump();
    expect(tester.widget<FilledButton>(button).onPressed, isNotNull);

    await tester.tap(button);
    await tester.pump();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );

    await tester.tap(find.text('Sign up'));
    await tester.pumpAndSettle();
    expect(find.text('Email address'), findsOneWidget);
  });
}
