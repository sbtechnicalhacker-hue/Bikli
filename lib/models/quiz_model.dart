import 'package:cloud_firestore/cloud_firestore.dart';
import 'question_model.dart';

enum QuizCategory {
  mathematics('Mathematics', '🔢'),
  science('Science', '🔬'),
  history('History', '📚'),
  geography('Geography', '🌍'),
  generalKnowledge('General Knowledge', '🧠'),
  custom('Custom', '⚙️');

  const QuizCategory(this.displayName, this.icon);
  final String displayName;
  final String icon;
}

enum QuizDifficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const QuizDifficulty(this.displayName);
  final String displayName;
}

class QuizModel {
  final String id;
  final String title;
  final QuizCategory category;
  final QuizDifficulty difficulty;
  final List<QuestionModel> questions;
  final DateTime createdAt;
  final String? customTopic;

  const QuizModel({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.questions,
    required this.createdAt,
    this.customTopic,
  });

  factory QuizModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return QuizModel(
      id: doc.id,
      title: data['title'] ?? '',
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
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      customTopic: data['customTopic'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'category': category.name,
      'difficulty': difficulty.name,
      'questions': questions.map((q) => q.toJson()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'customTopic': customTopic,
    };
  }

  QuizModel copyWith({
    String? id,
    String? title,
    QuizCategory? category,
    QuizDifficulty? difficulty,
    List<QuestionModel>? questions,
    DateTime? createdAt,
    String? customTopic,
  }) {
    return QuizModel(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      questions: questions ?? this.questions,
      createdAt: createdAt ?? this.createdAt,
      customTopic: customTopic ?? this.customTopic,
    );
  }

  int get totalQuestions => questions.length;
  
  int get correctAnswers => questions
      .where((q) => q.isCorrect == true)
      .length;
  
  double get scorePercentage => totalQuestions > 0 
      ? (correctAnswers / totalQuestions) * 100 
      : 0.0;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuizModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}