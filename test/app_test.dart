import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  testWidgets('hotel reservation app launches successfully', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ReservationPage()));

    expect(find.text('Hotel Reservation'), findsOneWidget);
    expect(find.text('Guest Information'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
