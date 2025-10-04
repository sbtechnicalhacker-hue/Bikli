/// Question model representing a single quiz question
class QuestionModel {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  String? userAnswer;

  QuestionModel({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.userAnswer,
  });

  /// Create QuestionModel from JSON (Gemini API response)
  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: json['correct_answer'] ?? '',
      explanation: json['explanation'] ?? '',
      userAnswer: json['user_answer'],
    );
  }

  /// Convert QuestionModel to JSON for storage
  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correct_answer': correctAnswer,
      'explanation': explanation,
      'user_answer': userAnswer,
    };
  }

  /// Check if the user's answer is correct
  bool isCorrect() {
    return userAnswer != null && userAnswer == correctAnswer;
  }

  /// Create a copy with updated fields
  QuestionModel copyWith({
    String? question,
    List<String>? options,
    String? correctAnswer,
    String? explanation,
    String? userAnswer,
  }) {
    return QuestionModel(
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      userAnswer: userAnswer ?? this.userAnswer,
    );
  }
}
