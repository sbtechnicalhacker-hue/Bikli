import 'package:cloud_firestore/cloud_firestore.dart';
import 'quiz_model.dart';
import 'question_model.dart';

class QuizResultModel {
  final String id;
  final String userId;
  final String quizId;
  final QuizCategory category;
  final QuizDifficulty difficulty;
  final List<QuestionModel> questions;
  final int score;
  final int totalQuestions;
  final double percentage;
  final Duration timeTaken;
  final DateTime completedAt;
  final String? customTopic;

  const QuizResultModel({
    required this.id,
    required this.userId,
    required this.quizId,
    required this.category,
    required this.difficulty,
    required this.questions,
    required this.score,
    required this.totalQuestions,
    required this.percentage,
    required this.timeTaken,
    required this.completedAt,
    this.customTopic,
  });

  factory QuizResultModel.fromQuiz({
    required String id,
    required String userId,
    required QuizModel quiz,
    required Duration timeTaken,
    required DateTime completedAt,
  }) {
    final score = quiz.correctAnswers;
    final totalQuestions = quiz.totalQuestions;
    final percentage = totalQuestions > 0 ? (score / totalQuestions) * 100 : 0.0;

    return QuizResultModel(
      id: id,
      userId: userId,
      quizId: quiz.id,
      category: quiz.category,
      difficulty: quiz.difficulty,
      questions: quiz.questions,
      score: score,
      totalQuestions: totalQuestions,
      percentage: percentage,
      timeTaken: timeTaken,
      completedAt: completedAt,
      customTopic: quiz.customTopic,
    );
  }

  factory QuizResultModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuizResultModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      quizId: data['quizId'] ?? '',
      category: QuizCategory.values.firstWhere(
        (cat) => cat.name == data['category'],
        orElse: () => QuizCategory.generalKnowledge,
      ),
      difficulty: QuizDifficulty.values.firstWhere(
        (diff) => diff.name == data['difficulty'],
        orElse: () => QuizDifficulty.medium,
      ),
      questions: (data['questions'] as List<dynamic>?)
              ?.map((q) => QuestionModel.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
      score: data['score'] ?? 0,
      totalQuestions: data['totalQuestions'] ?? 0,
      percentage: (data['percentage'] ?? 0.0).toDouble(),
      timeTaken: Duration(seconds: data['timeTakenSeconds'] ?? 0),
      completedAt: (data['completedAt'] as Timestamp).toDate(),
      customTopic: data['customTopic'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'quizId': quizId,
      'category': category.name,
      'difficulty': difficulty.name,
      'questions': questions.map((q) => q.toJson()).toList(),
      'score': score,
      'totalQuestions': totalQuestions,
      'percentage': percentage,
      'timeTakenSeconds': timeTaken.inSeconds,
      'completedAt': Timestamp.fromDate(completedAt),
      'customTopic': customTopic,
    };
  }

  String get formattedTime {
    final minutes = timeTaken.inMinutes;
    final seconds = timeTaken.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get gradeString {
    if (percentage >= 90) return 'A+';
    if (percentage >= 80) return 'A';
    if (percentage >= 70) return 'B';
    if (percentage >= 60) return 'C';
    if (percentage >= 50) return 'D';
    return 'F';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizResultModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}