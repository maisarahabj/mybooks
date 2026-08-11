import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mybooks_app/features/authentication/view/login_screen.dart';

void main() {
  testWidgets('Login screen displays validation feedback for empty input', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    await tester.tap(find.text('Sign In'));
    await tester.pump();

    expect(find.byType(SnackBar), findsOneWidget);
  });
}
