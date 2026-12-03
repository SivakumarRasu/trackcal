import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trackcal/features/authentication/data/accounts.dart';
import 'package:trackcal/features/authentication/presentation/account_page.dart';

class TestAccounts extends Fake implements Accounts {
  String? registered, resetEmail;
  @override
  Stream<Identity?> get identities => Stream.value(null);
  @override
  Future<void> register(String email, String password) async {
    registered = email;
  }

  @override
  Future<void> reset(String email) async {
    resetEmail = email;
  }
}

void main() {
  testWidgets(
    'Registration requires consent, and password recovery uses email only',
    (tester) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final accounts = TestAccounts();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [accountsProvider.overrideWith((_) async => accounts)],
          child: const MaterialApp(home: AccountPage()),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Sign Up'));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.widgetWithText(TextField, 'Full Name'),
        'Guest User',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Email Address'),
        'guest@example.test',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'example-password',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Confirm Password'),
        'example-password',
      );
      expect(
        tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
        isNull,
      );
      await tester.tap(find.byType(CheckboxListTile));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(accounts.registered, 'guest@example.test');
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Forgot Password?'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, 'Password'), findsNothing);
      await tester.tap(find.byType(FilledButton));
      await tester.pumpAndSettle();
      expect(accounts.resetEmail, 'guest@example.test');
    },
  );
}
