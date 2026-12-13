import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:hotel_reservation_app/gemini_page.dart';
import 'package:hotel_reservation_app/services/gemini_service.dart';

class MockGeminiService extends Mock implements GeminiService {}

void main() {
  late MockGeminiService mockGeminiService;

  setUp(() {
    mockGeminiService = MockGeminiService();
  });

  testWidgets('Gemini page displays its main interface', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: mockGeminiService)),
    );

    expect(find.text('Gemini AI Assistant'), findsOneWidget);
    expect(find.text('Ask Gemini'), findsNWidgets(2));
    expect(find.text('Your question'), findsOneWidget);
  });

  testWidgets('empty question does not call Gemini service', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: mockGeminiService)),
    );

    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    verifyNever(() => mockGeminiService.askQuestion(any()));
    expect(find.text('Gemini Response'), findsNothing);
  });

  testWidgets('successful question displays Gemini response', (tester) async {
    when(
      () => mockGeminiService.askQuestion(any()),
    ).thenAnswer((_) async => 'Choose a hotel based on location and budget.');

    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: mockGeminiService)),
    );

    await tester.enterText(
      find.byType(TextField),
      'How should I choose a hotel?',
    );

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.text('Gemini Response'), findsOneWidget);
    expect(
      find.text('Choose a hotel based on location and budget.'),
      findsOneWidget,
    );

    verify(() => mockGeminiService.askQuestion('How should I choose a hotel?'))
        .called(1);
  });

  testWidgets('service error displays an error message', (tester) async {
    when(() => mockGeminiService.askQuestion(any()))
        .thenThrow(Exception('Service unavailable'));

    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: mockGeminiService)),
    );

    await tester.enterText(find.byType(TextField), 'Test question');

    await tester.tap(find.byType(FilledButton));
    await tester.pump();
    await tester.pumpAndSettle();

    expect(find.textContaining('Unable to get an answer:'), findsOneWidget);
    expect(find.textContaining('Service unavailable'), findsOneWidget);
  });

  testWidgets('loading state disables button and shows progress indicator', (
    tester,
  ) async {
    final completer = Completer<String>();

    when(() => mockGeminiService.askQuestion(any()))
        .thenAnswer((_) => completer.future);

    await tester.pumpWidget(
      MaterialApp(home: GeminiPage(geminiService: mockGeminiService)),
    );

    await tester.enterText(find.byType(TextField), 'Test question');
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(find.text('Generating...'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);

    completer.complete('Test answer');
    await tester.pumpAndSettle();

    expect(find.text('Test answer'), findsOneWidget);
  });
}
