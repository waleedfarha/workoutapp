import 'package:calorie_count_app/auth_service.dart';
import 'package:calorie_count_app/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

class FakeAuth implements AuthService {
  AuthSession session = AuthSession.signedOut;
  String? _email;
  int sentEmails = 0;
  bool failSend = false;
  bool verified = false;

  @override
  String? get email => _email;
  @override
  Future<AuthSession> restoreSession() async => session;
  @override
  Future<void> signUp(String email, String password) async {
    _email = email;
    session = AuthSession.unverified;
  }

  @override
  Future<bool> signIn(String email, String password) async {
    _email = email;
    return verified || session == AuthSession.verified;
  }

  @override
  Future<void> sendVerificationEmail() async {
    if (failSend) throw StateError('Failed');
    sentEmails++;
  }

  @override
  Future<bool> checkEmailVerified() async {
    if (!verified) return false;
    session = AuthSession.signedOut;
    return true;
  }

  @override
  Future<void> signOut() async {
    session = AuthSession.signedOut;
    _email = null;
  }
}

Future<void> start(WidgetTester tester, FakeAuth auth) async {
  await tester.pumpWidget(MyApp(auth: auth));
  await tester.pumpAndSettle();
}

Future<void> fillCredentials(WidgetTester tester, {bool signUp = false}) async {
  await tester.enterText(find.byType(TextFormField).at(0), 'test@example.com');
  await tester.enterText(find.byType(TextFormField).at(1), 'password');
  if (signUp) {
    await tester.enterText(find.byType(TextFormField).at(2), 'password');
  }
}

void main() {
  testWidgets('welcome buttons open the correct auth pages', (tester) async {
    await start(tester, FakeAuth());
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Create account'), findsOneWidget);
    await tester.ensureVisible(find.text('Sign In'));
    await tester.tap(find.text('Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
  });

  testWidgets('signup validates form then verifies email link', (tester) async {
    final auth = FakeAuth();
    await start(tester, auth);
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'password');
    await tester.enterText(find.byType(TextFormField).at(2), 'different');
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign Up'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Passwords do not match.'), findsOneWidget);
    await fillCredentials(tester, signUp: true);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign Up'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign Up'));
    await tester.pumpAndSettle();
    expect(auth.sentEmails, 1);
    expect(find.text('Verify your email'), findsOneWidget);
    await tester.tap(find.text("I've verified my email"));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Your email is not verified yet. Open the link in your email, then try again.',
      ),
      findsOneWidget,
    );
    expect(find.text('Verify your email'), findsOneWidget);
    auth.verified = true;
    await tester.tap(find.text("I've verified my email"));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Email verified. You can now sign in.'), findsOneWidget);
    await fillCredentials(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Omifit'), findsOneWidget);
  });

  testWidgets(
    'unverified sign in directs to verification and supports resend',
    (tester) async {
      final auth = FakeAuth()..session = AuthSession.signedOut;
      await start(tester, auth);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();
      await fillCredentials(tester);
      await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
      await tester.pumpAndSettle();
      expect(find.text('Verify your email'), findsOneWidget);
      expect(auth.sentEmails, 0);
      await tester.tap(find.text('Resend verification email'));
      await tester.pumpAndSettle();
      expect(auth.sentEmails, 1);
      await tester.ensureVisible(find.text('Back to sign in'));
      await tester.tap(find.text('Back to sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Welcome back'), findsOneWidget);
    },
  );

  testWidgets('delivery failure leaves verification available for retry', (
    tester,
  ) async {
    final auth = FakeAuth()..failSend = true;
    await start(tester, auth);
    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();
    await fillCredentials(tester, signUp: true);
    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Sign Up'));
    await tester.tap(find.widgetWithText(FilledButton, 'Sign Up'));
    await tester.pumpAndSettle();
    expect(find.text('Verify your email'), findsOneWidget);
    expect(
      find.text(
        'Could not send verification email: Something went wrong. Please try again.',
      ),
      findsOneWidget,
    );
    auth.failSend = false;
    await tester.tap(find.text('Resend verification email'));
    await tester.pumpAndSettle();
    expect(find.text('A verification email has been sent.'), findsOneWidget);
  });

  testWidgets('verified user can sign in and out', (tester) async {
    final auth = FakeAuth();
    await start(tester, auth);
    auth.session = AuthSession.verified;
    await tester.tap(find.text('Get Started'));
    await tester.pumpAndSettle();
    await fillCredentials(tester);
    await tester.tap(find.widgetWithText(FilledButton, 'Sign In'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome to Omifit'), findsOneWidget);
    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();
    expect(find.text('Get Started'), findsOneWidget);
  });

  testWidgets('restores an unverified session', (tester) async {
    final auth = FakeAuth()..session = AuthSession.unverified;
    await start(tester, auth);
    expect(find.text('Verify your email'), findsOneWidget);
  });

  testWidgets(
    'calculator validates inputs, calculates and clears stale results',
    (tester) async {
      final auth = FakeAuth()..session = AuthSession.verified;
      await start(tester, auth);

      expect(find.text('Welcome to Omifit'), findsOneWidget);
      expect(find.text('Daily maintenance estimate'), findsNothing);
      await tester.tap(find.text('Calorie calculator'));
      await tester.pumpAndSettle();
      expect(find.text('Daily maintenance estimate'), findsOneWidget);

      await tester.ensureVisible(find.text('Calculate calories'));
      await tester.tap(find.text('Calculate calories'));
      await tester.pumpAndSettle();
      expect(find.text('Select an option.'), findsOneWidget);
      expect(find.text('Select an activity level.'), findsOneWidget);
      expect(find.text('Enter a whole number from 18 to 120.'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Height (cm)'),
        '175',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Weight (kg)'),
        '70',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Age (years)'),
        '30',
      );
      await tester.ensureVisible(find.text('Sex used for calculation'));
      await tester.tap(find.text('Sex used for calculation'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Male').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Activity level'));
      await tester.tap(find.text('Activity level'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Moderately active').last);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Calculate calories'));
      await tester.tap(find.text('Calculate calories'));
      await tester.pumpAndSettle();
      expect(find.text('2556 kcal / day'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Weight (kg)'),
        '71',
      );
      await tester.pumpAndSettle();
      expect(find.text('2556 kcal / day'), findsNothing);
      expect(find.text('-- kcal / day'), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Welcome to Omifit'), findsOneWidget);
      expect(find.text('Calorie calculator'), findsOneWidget);
      await tester.tap(find.text('Sign out'));
      await tester.pumpAndSettle();
      expect(find.text('Get Started'), findsOneWidget);
    },
  );
}
