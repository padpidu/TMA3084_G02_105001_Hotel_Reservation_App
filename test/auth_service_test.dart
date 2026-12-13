import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hotel_reservation_app/services/auth_service.dart';

class MockFirebaseAuth extends Mock implements FirebaseAuth {}

class MockUserCredential extends Mock implements UserCredential {}

class MockUser extends Mock implements User {}

void main() {
  late MockFirebaseAuth mockAuth;
  late AuthService authService;

  setUp(() {
    mockAuth = MockFirebaseAuth();
    authService = AuthService(auth: mockAuth);
  });

  group('AuthService', () {
    test('signUp trims email and passes password', () async {
      final credential = MockUserCredential();

      when(
        () => mockAuth.createUserWithEmailAndPassword(
          email: 'test@example.com',
          password: 'Password123!',
        ),
      ).thenAnswer((_) async => credential);

      final result = await authService.signUp(
        email: ' test@example.com ',
        password: 'Password123!',
      );

      expect(result, credential);
      verify(
        () => mockAuth.createUserWithEmailAndPassword(
          email: 'test@example.com',
          password: 'Password123!',
        ),
      ).called(1);
    });

    test('signIn trims email and passes password', () async {
      final credential = MockUserCredential();

      when(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'test@example.com',
          password: 'Password123!',
        ),
      ).thenAnswer((_) async => credential);

      final result = await authService.signIn(
        email: ' test@example.com ',
        password: 'Password123!',
      );

      expect(result, credential);
      verify(
        () => mockAuth.signInWithEmailAndPassword(
          email: 'test@example.com',
          password: 'Password123!',
        ),
      ).called(1);
    });

    test('authStateChanges returns Firebase auth stream', () {
      final user = MockUser();
      final stream = Stream<User?>.value(user);

      when(() => mockAuth.authStateChanges()).thenAnswer((_) => stream);

      expect(authService.authStateChanges, stream);
      verify(() => mockAuth.authStateChanges()).called(1);
    });

    test('signOut calls Firebase signOut', () async {
      when(() => mockAuth.signOut()).thenAnswer((_) async {});

      await authService.signOut();

      verify(() => mockAuth.signOut()).called(1);
    });
  });
}
