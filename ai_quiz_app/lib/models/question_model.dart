class Question {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;

  const Question({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
  });

  factory Question.fromMap(Map<String, dynamic> data) {
    return Question(
      question: data['question'] as String? ?? '',
      options: (data['options'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      correctAnswer: data['correct_answer'] as String? ?? data['correctAnswer'] as String? ?? '',
      explanation: data['explanation'] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() => {
        'question': question,
        'options': options,
        'correct_answer': correctAnswer,
        'explanation': explanation,
      };
}
