import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

import '../models/question_model.dart';
import '../services/gemini_service.dart';
import '../services/quiz_service.dart';

final geminiApiKeyProvider = Provider<String>((ref) {
  // Read from environment or secrets; fallback to empty
  return const String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');
});

final geminiServiceProvider = Provider<GeminiService>((ref) {
  final key = ref.watch(geminiApiKeyProvider);
  return GeminiService(key);
});

final quizServiceProvider = Provider<QuizService>((ref) => QuizService());

class QuizGenerationState {
  final bool isLoading;
  final List<Question> questions;
  final Object? error;

  const QuizGenerationState({
    required this.isLoading,
    required this.questions,
    required this.error,
  });

  factory QuizGenerationState.initial() => const QuizGenerationState(isLoading: false, questions: [], error: null);

  QuizGenerationState copyWith({bool? isLoading, List<Question>? questions, Object? error}) {
    return QuizGenerationState(
      isLoading: isLoading ?? this.isLoading,
      questions: questions ?? this.questions,
      error: error,
    );
  }
}

final quizGenerationProvider = StateNotifierProvider<QuizGenerationNotifier, QuizGenerationState>((ref) {
  return QuizGenerationNotifier(ref);
});

class QuizGenerationNotifier extends StateNotifier<QuizGenerationState> {
  final Ref ref;
  QuizGenerationNotifier(this.ref) : super(QuizGenerationState.initial());

  Future<void> generate({
    required String category,
    required String topic,
    required String difficulty,
    required int count,
  }) async {
    state = state.copyWith(isLoading: true, error: null);
    final cacheKey = '$category|$topic|$difficulty|$count';
    try {
      final cached = await ref.read(quizServiceProvider).getCachedQuestions(cacheKey);
      if (cached != null && cached.isNotEmpty) {
        state = state.copyWith(isLoading: false, questions: cached);
        return;
      }

      final questions = await ref.read(geminiServiceProvider).generateQuestions(
            number: count,
            topic: topic.isEmpty ? category : topic,
            difficulty: difficulty,
          );
      state = state.copyWith(isLoading: false, questions: questions);
      // fire and forget cache
      unawaited(ref.read(quizServiceProvider).cacheQuestions(cacheKey, questions));
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e);
    }
  }
}
