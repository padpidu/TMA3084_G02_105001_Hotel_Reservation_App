import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hotel_reservation_app/auth_page.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';

class MockAuthService extends Mock implements AuthService {}

class MockUserCredential extends Mock implements UserCredential {}

void main() {
  late MockAuthService mockAuthService;
  late MockUserCredential mockUserCredential;

  setUp(() {
    mockAuthService = MockAuthService();
    mockUserCredential = MockUserCredential();
  });

  Future<void> openAuthPage(
    WidgetTester tester, {
    AuthService? authService,
  }) async {
    await tester.pumpWidget(
      MaterialApp(home: AuthPage(authService: authService)),
    );
  }

  Future<void> openSignUpPage(WidgetTester tester) async {
    await openAuthPage(tester, authService: mockAuthService);
    await tester.tap(find.byType(TextButton).last);
    await tester.pump();
  }

  Future<void> enterLoginDetails(WidgetTester tester) async {
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'test@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
  }

  Future<void> enterSignUpDetails(WidgetTester tester) async {
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'test@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.enterText(find.byType(TextFormField).at(2), 'password123');
  }

  testWidgets('login page displays expected fields', (tester) async {
    await openAuthPage(tester);

    expect(find.text('Welcome Back'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('empty login form displays validation errors', (tester) async {
    await openAuthPage(tester);

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Please enter your email.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);
  });

  testWidgets('invalid email displays validation error', (tester) async {
    await openAuthPage(tester);

    await tester.enterText(find.byType(TextFormField).at(0), 'invalid-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');

    await tester.tap(find.text('Login'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });

  testWidgets('password visibility can be toggled', (tester) async {
    await openAuthPage(tester);

    final passwordField = find.byType(EditableText).at(1);

    expect(tester.widget<EditableText>(passwordField).obscureText, isTrue);

    await tester.tap(find.byIcon(Icons.visibility));
    await tester.pump();

    expect(tester.widget<EditableText>(passwordField).obscureText, isFalse);
  });

  testWidgets('sign up mode displays confirm password', (tester) async {
    await openSignUpPage(tester);

    expect(find.text('Create Account'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
    expect(find.text('Sign Up'), findsOneWidget);
  });

  testWidgets('sign up rejects weak passwords', (tester) async {
    await openSignUpPage(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'test@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), '123');
    await tester.enterText(find.byType(TextFormField).at(2), '123');

    await tester.tap(find.text('Sign Up'));
    await tester.pump();

    expect(
      find.text('Password must be at least 6 characters.'),
      findsOneWidget,
    );

    verifyNever(
      () => mockAuthService.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    );
  });

  testWidgets('sign up rejects mismatched passwords', (tester) async {
    await openSignUpPage(tester);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'test@example.com',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'password123');
    await tester.enterText(find.byType(TextFormField).at(2), 'different123');

    await tester.tap(find.text('Sign Up'));
    await tester.pump();

    expect(find.text('Passwords do not match.'), findsOneWidget);
  });

  testWidgets('successful login calls AuthService', (tester) async {
    when(
      () => mockAuthService.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => mockUserCredential);

    await openAuthPage(tester, authService: mockAuthService);
    await enterLoginDetails(tester);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    verify(
      () => mockAuthService.signIn(
        email: 'test@example.com',
        password: 'password123',
      ),
    ).called(1);
  });

  testWidgets('successful sign up calls AuthService', (tester) async {
    when(
      () => mockAuthService.signUp(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenAnswer((_) async => mockUserCredential);

    await openSignUpPage(tester);
    await enterSignUpDetails(tester);

    await tester.tap(find.text('Sign Up'));
    await tester.pumpAndSettle();

    verify(
      () => mockAuthService.signUp(
        email: 'test@example.com',
        password: 'password123',
      ),
    ).called(1);
  });

  testWidgets('login displays incorrect credentials error', (tester) async {
    when(
      () => mockAuthService.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(
      FirebaseAuthException(code: 'wrong-password', message: 'Wrong password'),
    );

    await openAuthPage(tester, authService: mockAuthService);
    await enterLoginDetails(tester);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(find.text('Incorrect email or password.'), findsOneWidget);
  });

  testWidgets('login displays unexpected error message', (tester) async {
    when(
      () => mockAuthService.signIn(
        email: any(named: 'email'),
        password: any(named: 'password'),
      ),
    ).thenThrow(Exception('Unexpected error'));

    await openAuthPage(tester, authService: mockAuthService);
    await enterLoginDetails(tester);

    await tester.tap(find.text('Login'));
    await tester.pumpAndSettle();

    expect(
      find.text('Something went wrong. Please try again.'),
      findsOneWidget,
    );
  });
}
