// Smoke tests for the unauthenticated app launch flow.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:focusnflow/main.dart';
import 'package:focusnflow/sign_in_page.dart';

void main() {
  testWidgets('shows login after the splash screen', (tester) async {
    await tester.pumpWidget(const FocusNFlowApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
  });

  testWidgets('signs in and opens the assignment tab', (tester) async {
    await tester.pumpWidget(const FocusNFlowApp());
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'student@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.tap(find.text('Log in'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Welcome, Student!'), findsOneWidget);
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Assignments'), findsOneWidget);
    expect(find.text('Research paper draft'), findsOneWidget);
  });

  testWidgets('Sign in requires an email and password', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SignInPage()));

    await tester.tap(find.text('Sign in'));
    await tester.pump();

    expect(find.text('Enter your email and password.'), findsOneWidget);
  });
}