import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../models/question_model.dart';
import '../../models/quiz_result_model.dart';
import '../../providers/auth_providers.dart';
import '../../services/progress_service.dart';
import '../../services/achievement_service.dart';
import '../../services/quiz_service.dart';
import '../../widgets/common_widgets.dart';

class ResultsView extends ConsumerWidget {
  const ResultsView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final extra = GoRouterState.of(context).extra as Map? ?? {};
    final score = extra['score'] as int? ?? 0;
    final questions = (extra['questions'] as List<Question>?) ?? [];
    final answers = (extra['answers'] as List<String>?) ?? [];
    final category = (extra['category'] as String?) ?? 'General Knowledge';

    final user = ref.watch(firebaseAuthProvider).currentUser;

    Future<void> _persist() async {
      if (user == null || questions.isEmpty) return;
      final result = QuizResult(
        id: '',
        userId: user.uid,
        category: category,
        score: score,
        timestamp: DateTime.now(),
        questions: questions,
        userAnswers: answers,
      );
      await ref.read(quizServiceProvider).saveQuizResult(result);
      await ProgressService().updateProgress(
        userId: user.uid,
        category: category,
        score: score,
        total: questions.length,
      );
      await AchievementService().checkAndAward(userId: user.uid, score: score, total: questions.length);
    }

    return ResponsiveScaffold(
      appBar: AppBar(title: const Text('Results')),
      body: FutureBuilder(
        future: _persist(),
        builder: (context, snapshot) {
          return ListView(
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Final Score: $score / ${questions.length}', style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          FilledButton(
                            onPressed: () => context.go('/play', extra: questions),
                            child: const Text('Retry Quiz'),
                          ),
                          const SizedBox(width: 8),
                          OutlinedButton(
                            onPressed: () => context.go('/generate'),
                            child: const Text('New Quiz'),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            tooltip: 'Share',
                            onPressed: () => Share.share('I scored $score/${questions.length} on AI Quiz!'),
                            icon: const Icon(Icons.share),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              for (int i = 0; i < questions.length; i++)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(questions[i].question, style: Theme.of(context).textTheme.titleMedium),
                        const SizedBox(height: 6),
                        Text('Your answer: ${i < answers.length ? answers[i] : '-'}'),
                        const SizedBox(height: 6),
                        Text('Correct answer: ${questions[i].correctAnswer}'),
                        const SizedBox(height: 6),
                        Text(questions[i].explanation),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
