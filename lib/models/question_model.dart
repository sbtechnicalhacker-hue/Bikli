class QuestionModel {
  final String question;
  final List<String> options;
  final String correctAnswer;
  final String explanation;
  final String? userAnswer;
  final bool? isCorrect;

  const QuestionModel({
    required this.question,
    required this.options,
    required this.correctAnswer,
    required this.explanation,
    this.userAnswer,
    this.isCorrect,
  });

  factory QuestionModel.fromJson(Map<String, dynamic> json) {
    return QuestionModel(
      question: json['question'] ?? '',
      options: List<String>.from(json['options'] ?? []),
      correctAnswer: json['correct_answer'] ?? '',
      explanation: json['explanation'] ?? '',
      userAnswer: json['user_answer'],
      isCorrect: json['is_correct'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'question': question,
      'options': options,
      'correct_answer': correctAnswer,
      'explanation': explanation,
      'user_answer': userAnswer,
      'is_correct': isCorrect,
    };
  }

  QuestionModel copyWith({
    String? question,
    List<String>? options,
    String? correctAnswer,
    String? explanation,
    String? userAnswer,
    bool? isCorrect,
  }) {
    return QuestionModel(
      question: question ?? this.question,
      options: options ?? this.options,
      correctAnswer: correctAnswer ?? this.correctAnswer,
      explanation: explanation ?? this.explanation,
      userAnswer: userAnswer ?? this.userAnswer,
      isCorrect: isCorrect ?? this.isCorrect,
    );
  }

  QuestionModel withAnswer(String answer) {
    return copyWith(
      userAnswer: answer,
      isCorrect: answer == correctAnswer,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is QuestionModel &&
        other.question == question &&
        other.correctAnswer == correctAnswer;
  }

  @override
  int get hashCode => question.hashCode ^ correctAnswer.hashCode;
}