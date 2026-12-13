import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:hotel_reservation_app/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app launches and displays the correct authentication state', (
    tester,
  ) async {
    await app.main();

    await tester.pumpAndSettle(const Duration(seconds: 1));

    expect(find.text('Hotel Reservation'), findsOneWidget);

    final loginPageVisible = find.text('Welcome Back').evaluate().isNotEmpty;

    final reservationPageVisible = find
        .text('Guest Information')
        .evaluate()
        .isNotEmpty;

    expect(
      loginPageVisible || reservationPageVisible,
      isTrue,
      reason:
          'The app should display either the login page or reservation page.',
    );
  });
}
