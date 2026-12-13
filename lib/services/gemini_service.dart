import 'package:firebase_ai/firebase_ai.dart';

abstract class GeminiModelClient {
  Future<String?> generate(String question);
}

class FirebaseGeminiModelClient implements GeminiModelClient {
  final GenerativeModel _model;

  FirebaseGeminiModelClient()
    : _model = FirebaseAI.googleAI().generativeModel(
        model: 'gemini-3.5-flash-lite',
      );

  @override
  Future<String?> generate(String question) async {
    final response = await _model.generateContent([Content.text(question)]);

    return response.text;
  }
}

class GeminiService {
  final GeminiModelClient _client;

  GeminiService({GeminiModelClient? client})
    : _client = client ?? FirebaseGeminiModelClient();

  Future<String> askQuestion(String question) async {
    if (question.trim().isEmpty) {
      throw ArgumentError('Please enter a question.');
    }

    final answer = await _client.generate(question.trim());

    if (answer == null || answer.trim().isEmpty) {
      throw Exception('Gemini returned an empty response.');
    }

    return answer;
  }
}
