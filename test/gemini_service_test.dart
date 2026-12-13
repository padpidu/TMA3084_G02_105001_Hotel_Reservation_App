import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hotel_reservation_app/services/gemini_service.dart';

class MockGeminiModelClient extends Mock implements GeminiModelClient {}

void main() {
  late MockGeminiModelClient mockClient;
  late GeminiService geminiService;

  setUp(() {
    mockClient = MockGeminiModelClient();
    geminiService = GeminiService(client: mockClient);
  });

  group('GeminiService', () {
    test('rejects an empty question', () async {
      expect(
        () => geminiService.askQuestion('   '),
        throwsA(isA<ArgumentError>()),
      );

      verifyNever(() => mockClient.generate(any()));
    });

    test('returns Gemini response text', () async {
      when(() => mockClient.generate('Hello?'))
          .thenAnswer((_) async => 'Hello from Gemini!');

      final result = await geminiService.askQuestion('Hello?');

      expect(result, 'Hello from Gemini!');
      verify(() => mockClient.generate('Hello?')).called(1);
    });

    test('trims question before sending it to Gemini', () async {
      when(() => mockClient.generate('What is Flutter?'))
          .thenAnswer((_) async => 'Flutter is a UI toolkit.');

      final result = await geminiService.askQuestion('  What is Flutter?  ');

      expect(result, 'Flutter is a UI toolkit.');
      verify(() => mockClient.generate('What is Flutter?')).called(1);
    });

    test('throws when Gemini returns empty response', () async {
      when(() => mockClient.generate('Hello?')).thenAnswer((_) async => '   ');

      expect(
        () => geminiService.askQuestion('Hello?'),
        throwsA(isA<Exception>()),
      );
    });

    test('throws when Gemini returns null', () async {
      when(() => mockClient.generate('Hello?')).thenAnswer((_) async => null);

      expect(
        () => geminiService.askQuestion('Hello?'),
        throwsA(isA<Exception>()),
      );
    });

    test('propagates Gemini API errors', () async {
      when(() => mockClient.generate('Hello?'))
          .thenThrow(Exception('Gemini API error'));

      expect(
        () => geminiService.askQuestion('Hello?'),
        throwsA(isA<Exception>()),
      );
    });
  });
}
