import 'question_model.dart';

enum Difficulty { easy, medium, hard }

enum Category { mathematics, science, history, geography, generalKnowledge, custom }

class Quiz {
  final String id;
  final Category category;
  final Difficulty difficulty;
  final String topic;
  final List<Question> questions;

  const Quiz({
    required this.id,
    required this.category,
    required this.difficulty,
    required this.topic,
    required this.questions,
  });
}
