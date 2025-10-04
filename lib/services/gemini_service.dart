import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/question_model.dart';
import '../models/quiz_model.dart';

class GeminiService {
  static const String _apiKey = 'YOUR_GEMINI_API_KEY'; // Replace with your actual API key
  late final GenerativeModel _model;

  GeminiService() {
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
      generationConfig: GenerationConfig(
        temperature: 0.7,
        topK: 40,
        topP: 0.95,
        maxOutputTokens: 2048,
      ),
    );
  }

  /// Generate quiz questions using Gemini AI
  Future<List<QuestionModel>> generateQuestions({
    required QuizCategory category,
    required QuizDifficulty difficulty,
    required int numberOfQuestions,
    String? customTopic,
  }) async {
    try {
      final topic = customTopic ?? category.displayName;
      final prompt = _buildPrompt(
        topic: topic,
        difficulty: difficulty.displayName,
        numberOfQuestions: numberOfQuestions,
      );

      final content = [Content.text(prompt)];
      final response = await _model.generateContent(content);

      if (response.text == null) {
        throw Exception('No response from Gemini API');
      }

      return _parseQuestions(response.text!);
    } catch (e) {
      throw Exception('Failed to generate questions: $e');
    }
  }

  /// Build the prompt for Gemini API
  String _buildPrompt({
    required String topic,
    required String difficulty,
    required int numberOfQuestions,
  }) {
    return '''
Generate a quiz with $numberOfQuestions questions about $topic at $difficulty level.

Requirements:
- Each question should be clear and unambiguous
- Provide exactly 4 multiple choice options (A, B, C, D)
- Only one option should be correct
- Include a brief explanation for the correct answer
- Questions should be appropriate for $difficulty difficulty level
- Avoid overly technical jargon unless necessary
- Make questions engaging and educational

Format each question as JSON with this exact structure:
{
  "question": "The question text here",
  "options": ["Option A", "Option B", "Option C", "Option D"],
  "correct_answer": "The correct option text (must match one of the options exactly)",
  "explanation": "Brief explanation of why this answer is correct"
}

Return ONLY a valid JSON array of questions, no additional text or formatting:
[
  {question1},
  {question2},
  ...
]

Topic: $topic
Difficulty: $difficulty
Number of questions: $numberOfQuestions
''';
  }

  /// Parse the JSON response from Gemini into QuestionModel objects
  List<QuestionModel> _parseQuestions(String response) {
    try {
      // Clean the response - remove any markdown formatting or extra text
      String cleanedResponse = response.trim();
      
      // Remove markdown code blocks if present
      if (cleanedResponse.startsWith('```json')) {
        cleanedResponse = cleanedResponse.substring(7);
      }
      if (cleanedResponse.startsWith('```')) {
        cleanedResponse = cleanedResponse.substring(3);
      }
      if (cleanedResponse.endsWith('```')) {
        cleanedResponse = cleanedResponse.substring(0, cleanedResponse.length - 3);
      }
      
      cleanedResponse = cleanedResponse.trim();

      // Find the JSON array in the response
      final startIndex = cleanedResponse.indexOf('[');
      final endIndex = cleanedResponse.lastIndexOf(']');
      
      if (startIndex == -1 || endIndex == -1) {
        throw Exception('No valid JSON array found in response');
      }
      
      final jsonString = cleanedResponse.substring(startIndex, endIndex + 1);
      final List<dynamic> jsonList = json.decode(jsonString);

      return jsonList.map((json) {
        if (json is! Map<String, dynamic>) {
          throw Exception('Invalid question format');
        }
        
        return QuestionModel.fromJson(json);
      }).toList();
    } catch (e) {
      throw Exception('Failed to parse questions: $e');
    }
  }

  /// Validate that questions meet quality standards
  bool _validateQuestions(List<QuestionModel> questions) {
    for (final question in questions) {
      // Check if question text is not empty
      if (question.question.trim().isEmpty) {
        return false;
      }
      
      // Check if there are exactly 4 options
      if (question.options.length != 4) {
        return false;
      }
      
      // Check if correct answer matches one of the options
      if (!question.options.contains(question.correctAnswer)) {
        return false;
      }
      
      // Check if explanation is not empty
      if (question.explanation.trim().isEmpty) {
        return false;
      }
      
      // Check for duplicate options
      if (question.options.toSet().length != 4) {
        return false;
      }
    }
    
    return true;
  }

  /// Generate a single question for testing purposes
  Future<QuestionModel> generateSingleQuestion({
    required String topic,
    required QuizDifficulty difficulty,
  }) async {
    final questions = await generateQuestions(
      category: QuizCategory.custom,
      difficulty: difficulty,
      numberOfQuestions: 1,
      customTopic: topic,
    );
    
    if (questions.isEmpty) {
      throw Exception('Failed to generate question');
    }
    
    return questions.first;
  }

  /// Check if API key is configured
  bool get isConfigured => _apiKey != 'YOUR_GEMINI_API_KEY' && _apiKey.isNotEmpty;
}