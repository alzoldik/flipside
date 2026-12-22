import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flipside/app/flipside_app.dart';
import 'package:flipside/features/auth/data/demo_auth_service.dart';
import 'package:flipside/features/auth/logic/email_rule.dart';

void main() {
  test('emails', () {
    expect(emailError(''), isNotNull);
    expect(emailError('someone'), isNotNull);
    expect(emailError('someone@example'), isNotNull);
    expect(emailError('some one@example.com'), isNotNull);
    expect(emailError('someone@example.com'), isNull);
  });

  Future<void> wait(WidgetTester tester, [int ms = 1500]) async {
    for (var i = 0; i < ms; i += 50) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> open(WidgetTester tester, String button) async {
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FlipsideApp());
    await tester.tap(find.text(button));
    await wait(tester, 600);
  }

  testWidgets('signing up sends a link and returns', (tester) async {
    await open(tester, 'Sign up');
    expect(find.text('Create your account'), findsOneWidget);
    await tester.tap(find.text('Send the link'));
    await tester.pump();
    expect(find.text('Enter your email'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'someone@example.com');
    await tester.pump();
    expect(find.text('Enter your email'), findsNothing);
    await tester.tap(find.text('Send the link'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await wait(tester);
    expect(find.text('Check your inbox'), findsOneWidget);

    await tester.tap(find.text('Done'));
    await wait(tester);
    expect(find.text('Check your inbox'), findsNothing);
    expect(find.text('Sign up'), findsOneWidget);
  });

  testWidgets('without a connection it can be tried again', (tester) async {
    await open(tester, 'Log in');
    expect(find.text('Good to see you'), findsOneWidget);
    await tester.enterText(
      find.byType(TextField),
      DemoAuthService.failingEmail,
    );
    await tester.tap(find.text('Send the link'));
    await wait(tester);
    expect(find.text("That didn't work. Try again."), findsOneWidget);
    expect(find.text('Send the link'), findsOneWidget);
  });

  testWidgets('leaving while it sends is fine', (tester) async {
    await open(tester, 'Log in');
    await tester.enterText(find.byType(TextField), 'someone@example.com');
    await tester.tap(find.text('Send the link'));
    await tester.pump();
    await tester.tapAt(const Offset(200, 60));
    await wait(tester, 2500);
    expect(find.byType(TextField), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
