/// Quiz result model for storing completed quiz results
class QuizResultModel {
  final String id;
  final String userId;
  final String category;
  final String topic;
  final String difficulty;
  final int score;
  final int totalQuestions;
  final double percentageScore;
  final DateTime timestamp;
  final List<Map<String, dynamic>> questions;

  QuizResultModel({
    required this.id,
    required this.userId,
    required this.category,
    required this.topic,
    required this.difficulty,
    required this.score,
    required this.totalQuestions,
    required this.percentageScore,
    required this.timestamp,
    required this.questions,
  });

  /// Create QuizResultModel from Firestore document
  factory QuizResultModel.fromMap(Map<String, dynamic> map, String id) {
    return QuizResultModel(
      id: id,
      userId: map['userId'] ?? '',
      category: map['category'] ?? '',
      topic: map['topic'] ?? '',
      difficulty: map['difficulty'] ?? '',
      score: map['score'] ?? 0,
      totalQuestions: map['totalQuestions'] ?? 0,
      percentageScore: (map['percentageScore'] ?? 0).toDouble(),
      timestamp: map['timestamp'] != null
          ? DateTime.parse(map['timestamp'])
          : DateTime.now(),
      questions: List<Map<String, dynamic>>.from(map['questions'] ?? []),
    );
  }

  /// Convert QuizResultModel to Map for Firestore
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'category': category,
      'topic': topic,
      'difficulty': difficulty,
      'score': score,
      'totalQuestions': totalQuestions,
      'percentageScore': percentageScore,
      'timestamp': timestamp.toIso8601String(),
      'questions': questions,
    };
  }
}
