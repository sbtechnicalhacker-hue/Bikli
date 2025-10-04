import 'question_model.dart';

class QuizResult {
  final String id;
  final String userId;
  final String category;
  final int score;
  final DateTime timestamp;
  final List<Question> questions;
  final List<String> userAnswers;

  const QuizResult({
    required this.id,
    required this.userId,
    required this.category,
    required this.score,
    required this.timestamp,
    required this.questions,
    required this.userAnswers,
  });

  Map<String, dynamic> toMap() => {
        'userID': userId,
        'category': category,
        'score': score,
        'timestamp': timestamp,
        'questions': questions.map((q) => q.toMap()).toList(),
        'userAnswers': userAnswers,
      };
}
