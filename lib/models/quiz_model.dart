import 'question_model.dart';

/// Quiz model representing a complete quiz
class QuizModel {
  final String id;
  final String category;
  final String difficulty;
  final String topic;
  final List<QuestionModel> questions;
  final DateTime createdAt;
  int currentQuestionIndex;
  int score;

  QuizModel({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.topic,
    required this.questions,
    required this.createdAt,
    this.currentQuestionIndex = 0,
    this.score = 0,
  });

  /// Create QuizModel from Firestore document
  factory QuizModel.fromMap(Map<String, dynamic> map, String id) {
    return QuizModel(
      id: id,
      category: map['category'] ?? '',
      difficulty: map['difficulty'] ?? '',
      topic: map['topic'] ?? '',
      questions: (map['questions'] as List<dynamic>?)
              ?.map((q) => QuestionModel.fromJson(q))
              .toList() ??
          [],
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'])
          : DateTime.now(),
      currentQuestionIndex: map['current_question_index'] ?? 0,
      score: map['score'] ?? 0,
    );
  }

  /// Convert QuizModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'category': category,
      'difficulty': difficulty,
      'topic': topic,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'current_question_index': currentQuestionIndex,
      'score': score,
    };
  }

  /// Get the current question
  QuestionModel? get currentQuestion {
    if (currentQuestionIndex >= 0 && currentQuestionIndex < questions.length) {
      return questions[currentQuestionIndex];
    }
    return null;
  }

  /// Check if quiz is completed
  bool get isCompleted => currentQuestionIndex >= questions.length;

  /// Get the percentage score
  double get percentageScore {
    if (questions.isEmpty) return 0.0;
    return (score / questions.length) * 100;
  }

  /// Move to next question
  void nextQuestion() {
    if (currentQuestionIndex < questions.length) {
      currentQuestionIndex++;
    }
  }

  /// Calculate total score
  void calculateScore() {
    score = questions.where((q) => q.isCorrect()).length;
  }

  /// Create a copy with updated fields
  QuizModel copyWith({
    String? id,
    String? category,
    String? difficulty,
    String? topic,
    List<QuestionModel>? questions,
    DateTime? createdAt,
    int? currentQuestionIndex,
    int? score,
  }) {
    return QuizModel(
      id: id ?? this.id,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      topic: topic ?? this.topic,
      questions: questions ?? this.questions,
      createdAt: createdAt ?? this.createdAt,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      score: score ?? this.score,
    );
  }
}
