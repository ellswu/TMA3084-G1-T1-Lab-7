import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servicehive/pages/login_page.dart';
import 'package:servicehive/pages/register_page.dart';
import 'package:servicehive/services/auth_service.dart';

/// Always rejects the login, to test the error message.
class FailingAuthService extends AuthService {
  FailingAuthService() : super(auth: MockFirebaseAuth());

  @override
  Future<void> login(String email, String password) async {
    throw FirebaseAuthException(code: 'invalid-credential');
  }
}

Future<void> submitLogin(WidgetTester tester) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'a@test.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
  await tester.tap(find.widgetWithText(FilledButton, 'Login'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login requires both fields', (tester) async {
    final auth = AuthService(auth: MockFirebaseAuth());
    await tester.pumpWidget(MaterialApp(home: LoginPage(auth: auth)));

    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pump();

    expect(find.text('Email is required'), findsOneWidget);
    expect(find.text('Password is required'), findsOneWidget);
  });

  testWidgets('valid login signs the user in', (tester) async {
    final mock = MockFirebaseAuth();
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(auth: AuthService(auth: mock)),
      ),
    );

    await submitLogin(tester);

    expect(mock.currentUser, isNotNull);
  });

  testWidgets('failed login shows an error', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: LoginPage(auth: FailingAuthService())),
    );

    await submitLogin(tester);

    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('register rejects mismatched passwords', (tester) async {
    final auth = AuthService(auth: MockFirebaseAuth());
    await tester.pumpWidget(MaterialApp(home: RegisterPage(auth: auth)));

    await tester.enterText(find.byType(TextFormField).at(0), 'a@test.com');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret123');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret999');
    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pump();

    expect(find.text('Passwords do not match'), findsOneWidget);
  });
}
