import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hotel_reservation_app/services/firestore_service.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUser extends Mock implements User {}

void main() {
  late FakeFirebaseFirestore fakeFirestore;
  late MockFirebaseAuth mockAuth;
  late MockUser mockUser;
  late FirestoreService firestoreService;

  setUp(() {
    fakeFirestore = FakeFirebaseFirestore();
    mockAuth = MockFirebaseAuth();
    mockUser = MockUser();

    firestoreService = FirestoreService(
      firestore: fakeFirestore,
      auth: mockAuth,
    );
  });

  group('FirestoreService', () {
    test('throws exception when user is not signed in', () async {
      when(() => mockAuth.currentUser).thenReturn(null);

      expect(
        () => firestoreService.createReservation(
          guestName: 'Test Guest',
          email: 'test@example.com',
          phone: '0123456789',
          checkInDate: DateTime(2027, 1, 10),
          roomType: 'Double Room',
          pricePerNight: 180,
        ),
        throwsA(
          isA<Exception>().having(
            (error) => error.toString(),
            'message',
            contains('You must be signed in'),
          ),
        ),
      );

      verify(() => mockAuth.currentUser).called(1);
    });

    test('creates reservation and returns document ID', () async {
      when(() => mockAuth.currentUser).thenReturn(mockUser);
      when(() => mockUser.uid).thenReturn('test-user-123');

      final checkInDate = DateTime(2027, 1, 10);

      final result = await firestoreService.createReservation(
        guestName: 'Test Guest',
        email: 'test@example.com',
        phone: '0123456789',
        checkInDate: checkInDate,
        roomType: 'Double Room',
        pricePerNight: 180,
      );

      expect(result, isNotEmpty);

      final reservations = await fakeFirestore.collection('reservations').get();

      expect(reservations.docs, hasLength(1));

      final data = reservations.docs.first.data();

      expect(data['userId'], 'test-user-123');
      expect(data['hotelId'], 'hotel_001');
      expect(data['guestName'], 'Test Guest');
      expect(data['email'], 'test@example.com');
      expect(data['phone'], '0123456789');
      expect(data['checkInDate'], Timestamp.fromDate(checkInDate));
      expect(data['roomType'], 'Double Room');
      expect(data['pricePerNight'], 180);
      expect(data['createdAt'], isA<Timestamp>());
      expect(data['status'], 'pending');
    });
  });
}
