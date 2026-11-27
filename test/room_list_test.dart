
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_reservation_app/main.dart';

void main() {
  testWidgets('room list displays all three rooms', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RoomListPage()),
    );

    expect(find.text('Double Room'), findsOneWidget);
    expect(find.text('King Room'), findsOneWidget);
    expect(find.text('Family Room'), findsOneWidget);
  });

  testWidgets('room details expand when tapped', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RoomListPage()),
    );

    await tester.tap(find.text('Double Room'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Two guests, one double bed, city view. RM 180 per night.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('king room details expand when tapped', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: RoomListPage()),
    );

    await tester.tap(find.text('King Room'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Two guests, one king bed, sea view. RM 240 per night.',
      ),
      findsOneWidget,
    );
  });
}
