import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/quiz_model.dart';
import '../models/question_model.dart';
import '../models/quiz_result_model.dart';
import '../services/gemini_service.dart';
import '../services/firestore_service.dart';
import 'package:uuid/uuid.dart';

/// Gemini service provider
final geminiServiceProvider = Provider<GeminiService>((ref) => GeminiService());

/// Firestore service provider
final firestoreServiceProvider = Provider<FirestoreService>((ref) => FirestoreService());

/// Current quiz provider
final currentQuizProvider = StateNotifierProvider<QuizController, QuizModel?>((ref) {
  final geminiService = ref.watch(geminiServiceProvider);
  final firestoreService = ref.watch(firestoreServiceProvider);
  return QuizController(geminiService, firestoreService);
});

/// Quiz controller for managing quiz state
class QuizController extends StateNotifier<QuizModel?> {
  final GeminiService _geminiService;
  final FirestoreService _firestoreService;

  QuizController(this._geminiService, this._firestoreService) : super(null);

  /// Generate a new quiz
  Future<void> generateQuiz({
    required String category,
    required String difficulty,
    required String topic,
    required int numberOfQuestions,
  }) async {
    try {
      // Generate questions using Gemini
      final questions = await _geminiService.generateQuiz(
        topic: topic,
        difficulty: difficulty,
        numberOfQuestions: numberOfQuestions,
      );

      // Create quiz model
      final quiz = QuizModel(
        id: const Uuid().v4(),
        category: category,
        difficulty: difficulty,
        topic: topic,
        questions: questions,
        createdAt: DateTime.now(),
      );

      state = quiz;
    } catch (e) {
      rethrow;
    }
  }

  /// Answer current question
  void answerQuestion(String answer) {
    if (state == null) return;

    final currentQuestion = state!.currentQuestion;
    if (currentQuestion == null) return;

    // Update question with user's answer
    final updatedQuestion = currentQuestion.copyWith(userAnswer: answer);
    final updatedQuestions = List<QuestionModel>.from(state!.questions);
    updatedQuestions[state!.currentQuestionIndex] = updatedQuestion;

    state = state!.copyWith(questions: updatedQuestions);
  }

  /// Move to next question
  void nextQuestion() {
    if (state == null) return;
    
    final updatedQuiz = state!.copyWith(
      currentQuestionIndex: state!.currentQuestionIndex + 1,
    );
    
    state = updatedQuiz;
  }

  /// Complete quiz and save results
  Future<QuizResultModel?> completeQuiz(String userId) async {
    if (state == null) return null;

    try {
      // Calculate score
      state!.calculateScore();

      // Create quiz result
      final result = QuizResultModel(
        id: const Uuid().v4(),
        userId: userId,
        category: state!.category,
        topic: state!.topic,
        difficulty: state!.difficulty,
        score: state!.score,
        totalQuestions: state!.questions.length,
        percentageScore: state!.percentageScore,
        timestamp: DateTime.now(),
        questions: state!.questions.map((q) => q.toJson()).toList(),
      );

      // Save to Firestore
      await _firestoreService.saveQuizResult(result);

      return result;
    } catch (e) {
      rethrow;
    }
  }

  /// Reset quiz state
  void resetQuiz() {
    state = null;
  }

  /// Get current question
  QuestionModel? get currentQuestion => state?.currentQuestion;

  /// Check if quiz is completed
  bool get isCompleted => state?.isCompleted ?? false;

  /// Get progress percentage
  double get progress {
    if (state == null || state!.questions.isEmpty) return 0.0;
    return state!.currentQuestionIndex / state!.questions.length;
  }
}

/// Quiz results provider
final quizResultsProvider = FutureProvider.family<List<QuizResultModel>, String>(
  (ref, userId) async {
    final firestoreService = ref.watch(firestoreServiceProvider);
    return await firestoreService.getUserQuizResults(userId);
  },
);

/// User progress provider
final userProgressProvider = FutureProvider.family<Map<String, dynamic>, String>(
  (ref, userId) async {
    final firestoreService = ref.watch(firestoreServiceProvider);
    return await firestoreService.getUserProgress(userId);
  },
);

/// Quiz statistics provider
final quizStatisticsProvider = FutureProvider.family<List<Map<String, dynamic>>, String>(
  (ref, userId) async {
    final firestoreService = ref.watch(firestoreServiceProvider);
    return await firestoreService.getQuizStatisticsOverTime(userId, days: 30);
  },
);
