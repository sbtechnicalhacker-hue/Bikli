import 'dart:convert';

import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/question_model.dart';

class GeminiService {
  final GenerativeModel _model;

  GeminiService(String apiKey)
      : _model = GenerativeModel(model: 'gemini-1.5-pro', apiKey: apiKey);

  Future<List<Question>> generateQuestions({
    required int number,
    required String topic,
    required String difficulty,
  }) async {
    final prompt =
        'Generate a quiz with $number questions about $topic at $difficulty level. '\
        'Format each question as JSON with:\n- question: string\n- options: list of 4 strings\n- correct_answer: string\n- explanation: string\nReturn only valid JSON array.';

    final response = await _model.generateContent([
      Content.text(prompt),
    ]);

    final text = response.text ?? '[]';

    // Try to extract JSON array from the response safely
    final jsonString = _extractJsonArray(text);

    final List<dynamic> data = json.decode(jsonString);
    return data.map((e) => Question.fromMap(e as Map<String, dynamic>)).toList();
  }

  String _extractJsonArray(String input) {
    final start = input.indexOf('[');
    final end = input.lastIndexOf(']');
    if (start != -1 && end != -1 && end > start) {
      return input.substring(start, end + 1);
    }
    return '[]';
  }
}
