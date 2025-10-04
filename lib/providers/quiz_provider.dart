import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quiz_model.dart';
import '../models/question_model.dart';
import '../models/quiz_result_model.dart';
import '../services/quiz_service.dart';
import '../services/gemini_service.dart';

// Service providers
final quizServiceProvider = Provider<QuizService>((ref) {
  return QuizService();
});

final geminiServiceProvider = Provider<GeminiService>((ref) {
  return GeminiService();
});

// Quiz generation state
class QuizGenerationState {
  final bool isLoading;
  final List<QuestionModel> questions;
  final String? error;

  const QuizGenerationState({
    this.isLoading = false,
    this.questions = const [],
    this.error,
  });

  QuizGenerationState copyWith({
    bool? isLoading,
    List<QuestionModel>? questions,
    String? error,
  }) {
    return QuizGenerationState(
      isLoading: isLoading ?? this.isLoading,
      questions: questions ?? this.questions,
      error: error,
    );
  }
}

// Quiz generation notifier
class QuizGenerationNotifier extends StateNotifier<QuizGenerationState> {
  QuizGenerationNotifier(this._geminiService) : super(const QuizGenerationState());

  final GeminiService _geminiService;

  Future<void> generateQuiz({
    required QuizCategory category,
    required QuizDifficulty difficulty,
    required int numberOfQuestions,
    String? customTopic,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final questions = await _geminiService.generateQuestions(
        category: category,
        difficulty: difficulty,
        numberOfQuestions: numberOfQuestions,
        customTopic: customTopic,
      );

      state = state.copyWith(
        isLoading: false,
        questions: questions,
      );
    } catch (error) {
      state = state.copyWith(
        isLoading: false,
        error: error.toString(),
      );
    }
  }

  void clearQuestions() {
    state = const QuizGenerationState();
  }
}

final quizGenerationProvider = StateNotifierProvider<QuizGenerationNotifier, QuizGenerationState>((ref) {
  final geminiService = ref.watch(geminiServiceProvider);
  return QuizGenerationNotifier(geminiService);
});

// Current quiz state for playing
class CurrentQuizState {
  final QuizModel? quiz;
  final int currentQuestionIndex;
  final List<QuestionModel> answeredQuestions;
  final DateTime? startTime;
  final bool isCompleted;

  const CurrentQuizState({
    this.quiz,
    this.currentQuestionIndex = 0,
    this.answeredQuestions = const [],
    this.startTime,
    this.isCompleted = false,
  });

  CurrentQuizState copyWith({
    QuizModel? quiz,
    int? currentQuestionIndex,
    List<QuestionModel>? answeredQuestions,
    DateTime? startTime,
    bool? isCompleted,
  }) {
    return CurrentQuizState(
      quiz: quiz ?? this.quiz,
      currentQuestionIndex: currentQuestionIndex ?? this.currentQuestionIndex,
      answeredQuestions: answeredQuestions ?? this.answeredQuestions,
      startTime: startTime ?? this.startTime,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  QuestionModel? get currentQuestion {
    if (quiz == null || currentQuestionIndex >= quiz!.questions.length) {
      return null;
    }
    return quiz!.questions[currentQuestionIndex];
  }

  int get totalQuestions => quiz?.questions.length ?? 0;
  
  bool get hasNextQuestion => currentQuestionIndex < totalQuestions - 1;
  
  Duration get elapsedTime => startTime != null 
      ? DateTime.now().difference(startTime!) 
      : Duration.zero;
}

// Current quiz notifier
class CurrentQuizNotifier extends StateNotifier<CurrentQuizState> {
  CurrentQuizNotifier() : super(const CurrentQuizState());

  void startQuiz(QuizModel quiz) {
    state = CurrentQuizState(
      quiz: quiz,
      currentQuestionIndex: 0,
      answeredQuestions: [],
      startTime: DateTime.now(),
      isCompleted: false,
    );
  }

  void answerQuestion(String answer) {
    if (state.currentQuestion == null) return;

    final answeredQuestion = state.currentQuestion!.withAnswer(answer);
    final updatedAnsweredQuestions = [...state.answeredQuestions, answeredQuestion];

    // Update the quiz with the answered question
    final updatedQuestions = [...state.quiz!.questions];
    updatedQuestions[state.currentQuestionIndex] = answeredQuestion;
    final updatedQuiz = state.quiz!.copyWith(questions: updatedQuestions);

    state = state.copyWith(
      quiz: updatedQuiz,
      answeredQuestions: updatedAnsweredQuestions,
    );
  }

  void nextQuestion() {
    if (state.hasNextQuestion) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex + 1,
      );
    } else {
      completeQuiz();
    }
  }

  void previousQuestion() {
    if (state.currentQuestionIndex > 0) {
      state = state.copyWith(
        currentQuestionIndex: state.currentQuestionIndex - 1,
      );
    }
  }

  void completeQuiz() {
    state = state.copyWith(isCompleted: true);
  }

  void resetQuiz() {
    state = const CurrentQuizState();
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < state.totalQuestions) {
      state = state.copyWith(currentQuestionIndex: index);
    }
  }
}

final currentQuizProvider = StateNotifierProvider<CurrentQuizNotifier, CurrentQuizState>((ref) {
  return CurrentQuizNotifier();
});

// Quiz results provider
final userQuizResultsProvider = FutureProvider.family<List<QuizResultModel>, String>((ref, userId) async {
  final quizService = ref.watch(quizServiceProvider);
  return await quizService.getUserQuizResults(userId);
});

// User statistics provider
final userStatisticsProvider = FutureProvider.family<Map<String, dynamic>, String>((ref, userId) async {
  final quizService = ref.watch(quizServiceProvider);
  return await quizService.getUserStatistics(userId);
});

// Category quizzes provider
final categoryQuizzesProvider = FutureProvider.family<List<QuizModel>, QuizCategory>((ref, category) async {
  final quizService = ref.watch(quizServiceProvider);
  return await quizService.getQuizzesByCategory(category);
});

// Save quiz result provider
final saveQuizResultProvider = FutureProvider.family<String, QuizResultModel>((ref, result) async {
  final quizService = ref.watch(quizServiceProvider);
  return await quizService.saveQuizResult(result);
});

// Recent quiz results provider
final recentQuizResultsProvider = FutureProvider.family<List<QuizResultModel>, String>((ref, userId) async {
  final quizService = ref.watch(quizServiceProvider);
  return await quizService.getRecentQuizResults(userId: userId, limit: 5);
});

// Category leaderboard provider
final categoryLeaderboardProvider = FutureProvider.family<List<QuizResultModel>, QuizCategory>((ref, category) async {
  final quizService = ref.watch(quizServiceProvider);
  return await quizService.getCategoryLeaderboard(category: category);
});