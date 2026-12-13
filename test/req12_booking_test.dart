import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:hotel_reservation_app/main.dart';

const _nameError = 'Please enter your name';
const _nameLengthError = 'Name must have at least 3 characters';
const _emailError = 'Please enter your email';
const _phoneError = 'Please enter your phone number';
const _phoneFormatError = 'Use 10 or 11 digits, numbers only';
const _dateError = 'Choose a check-in date';
const _policyError = 'Please accept the hotel policy';

Future<void> pumpReservationPage(WidgetTester tester) async {
  tester.view.physicalSize = const Size(800, 2000);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(
    const MaterialApp(home: ReservationPage()),
  );
  await tester.pumpAndSettle();
}

Future<void> enterField(
  WidgetTester tester,
  String label,
  String text,
) async {
  final field = find.widgetWithText(TextFormField, label);
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.enterText(field, text);
  await tester.pump();
}

Future<void> tapContinue(WidgetTester tester) async {
  final button = find.text('Continue');
  await tester.ensureVisible(button);
  await tester.pumpAndSettle();
  await tester.tap(button);
  await tester.pumpAndSettle();
}

Future<void> pickCheckInDate(WidgetTester tester) async {
  final dateButton = find.text('Select Check-in Date');
  await tester.ensureVisible(dateButton);
  await tester.pumpAndSettle();
  await tester.tap(dateButton);
  await tester.pumpAndSettle();
  await tester.tap(find.text('OK'));
  await tester.pumpAndSettle();
}

Future<void> acceptPolicy(WidgetTester tester) async {
  final policy = find.text('I accept the hotel policy');
  await tester.ensureVisible(policy);
  await tester.pumpAndSettle();
  await tester.tap(policy);
  await tester.pumpAndSettle();
}

/// Fills every field with a valid value, except where overridden.
Future<void> fillValidDetails(
  WidgetTester tester, {
  String name = 'Alice Tan',
  String email = 'alice@example.com',
  String phone = '0123456789',
}) async {
  await enterField(tester, 'Full Name', name);
  await enterField(tester, 'Email Address', email);
  await enterField(tester, 'Phone Number', phone);
  await pickCheckInDate(tester);
  await acceptPolicy(tester);
}

void expectNoErrors(List<String> errors) {
  for (final error in errors) {
    expect(find.text(error), findsNothing, reason: 'Unexpected "$error"');
  }
}

void main() {
  testWidgets(
    'AC1: Continue with every field empty shows name, phone, check-in date, and policy errors',
    (tester) async {
      await pumpReservationPage(tester);

      await tapContinue(tester);

      expect(find.text(_nameError), findsOneWidget);
      expect(find.text(_phoneError), findsOneWidget);
      expect(find.text(_dateError), findsOneWidget);
      expect(find.text(_policyError), findsOneWidget);

      // The current implementation also validates email.
      expect(find.text(_emailError), findsOneWidget);

      // Navigation must not happen.
      expect(find.text('Choose Your Room'), findsNothing);
      expect(find.text('Available Rooms'), findsNothing);
    },
  );

  testWidgets(
    'AC2: Phone number with fewer than 10 digits shows the digits error',
    (tester) async {
      await pumpReservationPage(tester);

      // Everything valid except the phone number.
      await fillValidDetails(tester, phone: '12345');
      await tapContinue(tester);

      expect(find.text(_phoneFormatError), findsOneWidget);

      // Only the phone error should be present.
      expectNoErrors([
        _nameError,
        _nameLengthError,
        _emailError,
        _phoneError,
        _dateError,
        _policyError,
      ]);
      expect(find.text('Choose Your Room'), findsNothing);
      expect(find.text('Available Rooms'), findsNothing);
    },
  );

  testWidgets(
    'AC3: Name with fewer than 3 characters shows the name length error',
    (tester) async {
      await pumpReservationPage(tester);

      // Everything valid except the name.
      await fillValidDetails(tester, name: 'Al');
      await tapContinue(tester);

      expect(find.text(_nameLengthError), findsOneWidget);

      // Only the name error should be present.
      expectNoErrors([
        _nameError,
        _emailError,
        _phoneError,
        _phoneFormatError,
        _dateError,
        _policyError,
      ]);
      expect(find.text('Choose Your Room'), findsNothing);
      expect(find.text('Available Rooms'), findsNothing);
    },
  );

  testWidgets(
    'AC4: Valid name, email, phone, check-in date, and policy opens Available Rooms',
    (tester) async {
      await pumpReservationPage(tester);

      await fillValidDetails(tester);

      // The date was actually chosen (button label changed).
      expect(find.text('Select Check-in Date'), findsNothing);
      expect(find.textContaining('Check-in:'), findsOneWidget);

      // No validation errors before submitting.
      expectNoErrors([
        _nameError,
        _nameLengthError,
        _emailError,
        _phoneError,
        _phoneFormatError,
        _dateError,
        _policyError,
      ]);

      await tapContinue(tester);

      expect(find.text('Available Rooms'), findsOneWidget);
      expect(find.text('Choose Your Room'), findsOneWidget);
      // The reservation form is no longer the visible screen.
      expect(find.text('Guest Information'), findsNothing);
    },
  );

  // NOTE: This test fails against the current main.dart because the Form has
  // no autovalidateMode, so an existing error is not cleared until Continue is
  // tapped again. It passes once the name field (or Form) uses
  // autovalidateMode: AutovalidateMode.onUserInteraction.
  testWidgets(
    'AC5: Name error disappears after the guest types a valid name',
    (tester) async {
      await pumpReservationPage(tester);

      // Submit the empty form and confirm the name error appears.
      await tapContinue(tester);
      expect(find.text(_nameError), findsOneWidget);

      // Type a valid name, without tapping Continue again.
      await enterField(tester, 'Full Name', 'Alice Tan');
      await tester.pumpAndSettle();

      // The name error is gone.
      expect(find.text(_nameError), findsNothing);
      expect(find.text(_nameLengthError), findsNothing);

      // Only the name error cleared; the other errors are still shown.
      expect(find.text(_emailError), findsOneWidget);
      expect(find.text(_phoneError), findsOneWidget);
      expect(find.text(_dateError), findsOneWidget);
      expect(find.text(_policyError), findsOneWidget);
    },
  );
}