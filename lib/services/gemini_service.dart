import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/question_model.dart';

/// Gemini AI service for generating quiz questions
class GeminiService {
  late GenerativeModel _model;
  bool _initialized = false;

  /// Initialize Gemini service with API key
  void initialize(String apiKey) {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: apiKey,
    );
    _initialized = true;
  }

  /// Check if service is initialized
  bool get isInitialized => _initialized;

  /// Generate quiz questions using Gemini API
  Future<List<QuestionModel>> generateQuiz({
    required String topic,
    required String difficulty,
    required int numberOfQuestions,
  }) async {
    if (!_initialized) {
      throw Exception('Gemini service not initialized. Please provide API key.');
    }

    try {
      // Create the prompt for Gemini
      final prompt = _createPrompt(topic, difficulty, numberOfQuestions);

      // Generate content
      final response = await _model.generateContent([Content.text(prompt)]);
      
      if (response.text == null || response.text!.isEmpty) {
        throw Exception('Failed to generate quiz: Empty response from Gemini');
      }

      // Parse the response
      final questions = _parseResponse(response.text!);
      
      if (questions.isEmpty) {
        throw Exception('Failed to parse questions from Gemini response');
      }

      return questions;
    } catch (e) {
      if (e.toString().contains('API key')) {
        throw Exception('Invalid Gemini API key. Please check your configuration.');
      } else if (e.toString().contains('quota')) {
        throw Exception('API quota exceeded. Please try again later.');
      } else if (e.toString().contains('network') || e.toString().contains('connection')) {
        throw Exception('Network error. Please check your internet connection.');
      }
      throw Exception('Error generating quiz: $e');
    }
  }

  /// Create prompt for Gemini API
  String _createPrompt(String topic, String difficulty, int numberOfQuestions) {
    return '''
Generate a quiz with $numberOfQuestions multiple-choice questions about "$topic" at $difficulty difficulty level.

IMPORTANT: Return ONLY a valid JSON array, with no additional text, markdown formatting, or code blocks.

Each question should follow this exact JSON structure:
{
  "question": "The question text here?",
  "options": ["Option A", "Option B", "Option C", "Option D"],
  "correct_answer": "The exact correct option text",
  "explanation": "Brief explanation of why this is the correct answer"
}

Requirements:
- All 4 options must be plausible and related to the topic
- The correct_answer must EXACTLY match one of the options
- Questions should be appropriate for $difficulty difficulty level
- Explanations should be clear and educational
- Return ONLY the JSON array, no other text

Example format:
[
  {
    "question": "What is 2 + 2?",
    "options": ["3", "4", "5", "6"],
    "correct_answer": "4",
    "explanation": "2 + 2 equals 4 by basic addition."
  }
]
''';
  }

  /// Parse Gemini response and extract questions
  List<QuestionModel> _parseResponse(String response) {
    try {
      // Clean up the response
      String cleanedResponse = response.trim();
      
      // Remove markdown code blocks if present
      if (cleanedResponse.startsWith('```json')) {
        cleanedResponse = cleanedResponse.substring(7);
      } else if (cleanedResponse.startsWith('```')) {
        cleanedResponse = cleanedResponse.substring(3);
      }
      if (cleanedResponse.endsWith('```')) {
        cleanedResponse = cleanedResponse.substring(0, cleanedResponse.length - 3);
      }
      
      cleanedResponse = cleanedResponse.trim();

      // Try to find JSON array in the response
      final jsonStart = cleanedResponse.indexOf('[');
      final jsonEnd = cleanedResponse.lastIndexOf(']');
      
      if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
        cleanedResponse = cleanedResponse.substring(jsonStart, jsonEnd + 1);
      }

      // Parse JSON
      final List<dynamic> jsonList = jsonDecode(cleanedResponse);
      
      // Convert to QuestionModel objects
      final questions = jsonList.map((json) {
        try {
          return QuestionModel.fromJson(json as Map<String, dynamic>);
        } catch (e) {
          print('Error parsing individual question: $e');
          return null;
        }
      }).whereType<QuestionModel>().toList();

      return questions;
    } catch (e) {
      print('Error parsing Gemini response: $e');
      print('Response was: $response');
      
      // Return fallback questions if parsing fails
      return _getFallbackQuestions();
    }
  }

  /// Get fallback questions in case of API failure
  List<QuestionModel> _getFallbackQuestions() {
    return [
      QuestionModel(
        question: 'What is the capital of France?',
        options: ['London', 'Berlin', 'Paris', 'Madrid'],
        correctAnswer: 'Paris',
        explanation: 'Paris is the capital and largest city of France.',
      ),
      QuestionModel(
        question: 'What is 2 + 2?',
        options: ['3', '4', '5', '6'],
        correctAnswer: '4',
        explanation: '2 + 2 equals 4 by basic addition.',
      ),
      QuestionModel(
        question: 'Which planet is known as the Red Planet?',
        options: ['Venus', 'Mars', 'Jupiter', 'Saturn'],
        correctAnswer: 'Mars',
        explanation: 'Mars is called the Red Planet due to its reddish appearance.',
      ),
    ];
  }

  /// Validate generated questions
  bool _validateQuestions(List<QuestionModel> questions) {
    for (final question in questions) {
      if (question.question.isEmpty ||
          question.options.length != 4 ||
          question.correctAnswer.isEmpty ||
          !question.options.contains(question.correctAnswer)) {
        return false;
      }
    }
    return true;
  }
}
