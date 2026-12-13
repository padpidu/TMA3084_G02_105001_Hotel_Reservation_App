import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  testWidgets('reservation form displays all fields', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReservationPage()));

    expect(find.text('Guest Information'), findsOneWidget);
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Email Address'), findsOneWidget);
    expect(find.text('Phone Number'), findsOneWidget);
    expect(find.text('Select Check-in Date'), findsOneWidget);
    expect(find.text('I accept the hotel policy'), findsOneWidget);
  });

  testWidgets('empty form displays validation errors', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReservationPage()));

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Please enter your name'), findsOneWidget);
    expect(find.text('Please enter your email'), findsOneWidget);
    expect(find.text('Please enter your phone number'), findsOneWidget);
    expect(find.text('Choose a check-in date'), findsOneWidget);
    expect(find.text('Please accept the hotel policy'), findsOneWidget);
  });

  testWidgets('valid form navigates to room list', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReservationPage()));

    await tester.enterText(find.byType(TextFormField).at(0), 'Alex Tan');
    await tester.enterText(find.byType(TextFormField).at(1), 'alex@email.com');
    await tester.enterText(find.byType(TextFormField).at(2), '0123456789');

    await tester.tap(find.text('Select Check-in Date'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(CheckboxListTile));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Available Rooms'), findsOneWidget);
  });
}
