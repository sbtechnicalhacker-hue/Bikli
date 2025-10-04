import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/quiz_result_model.dart';
import '../../providers/quiz_provider.dart';
import '../../widgets/result_summary_card.dart';
import '../../widgets/question_review_card.dart';

class QuizResultsScreen extends ConsumerWidget {
  final String? resultId;

  const QuizResultsScreen({super.key, this.resultId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentQuiz = ref.watch(currentQuizProvider);
    
    // If we have a current quiz that's completed, use that
    // Otherwise, we'd need to fetch the result by ID from Firestore
    if (currentQuiz.isCompleted && currentQuiz.quiz != null) {
      final result = QuizResultModel.fromQuiz(
        id: resultId ?? DateTime.now().millisecondsSinceEpoch.toString(),
        userId: 'current_user', // This would come from auth provider
        quiz: currentQuiz.quiz!,
        timeTaken: currentQuiz.elapsedTime,
        completedAt: DateTime.now(),
      );
      
      return _buildResultsScreen(context, ref, result);
    }
    
    // If no current quiz, show loading or error
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
      ),
      body: const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red),
            SizedBox(height: 16),
            Text('No quiz results found'),
          ],
        ),
      ),
    );
  }

  Widget _buildResultsScreen(
    BuildContext context,
    WidgetRef ref,
    QuizResultModel result,
  ) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quiz Results'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () => _shareResults(result),
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Results Summary
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: ResultSummaryCard(result: result)
                  .animate()
                  .fadeIn(duration: 600.ms)
                  .slideY(begin: -0.3, end: 0),
            ),
          ),

          // Performance Analysis
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Performance Analysis',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _buildPerformanceMetric(
                        context,
                        'Accuracy',
                        '${result.percentage.toInt()}%',
                        Icons.target,
                        _getScoreColor(result.percentage),
                      ),
                      const SizedBox(height: 12),
                      _buildPerformanceMetric(
                        context,
                        'Time Taken',
                        result.formattedTime,
                        Icons.timer,
                        AppTheme.primaryColor,
                      ),
                      const SizedBox(height: 12),
                      _buildPerformanceMetric(
                        context,
                        'Grade',
                        result.gradeString,
                        Icons.grade,
                        _getScoreColor(result.percentage),
                      ),
                      const SizedBox(height: 12),
                      _buildPerformanceMetric(
                        context,
                        'Category',
                        result.category.displayName,
                        Icons.category,
                        AppTheme.primaryColor,
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 600.ms)
                  .slideY(begin: 0.3, end: 0),
            ),
          ),

          // Question Review Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Question Review',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              )
                  .animate()
                  .fadeIn(delay: 400.ms, duration: 600.ms)
                  .slideX(begin: -0.3, end: 0),
            ),
          ),

          // Questions List
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                final question = result.questions[index];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: QuestionReviewCard(
                    question: question,
                    questionNumber: index + 1,
                  )
                      .animate()
                      .fadeIn(delay: (600 + index * 100).ms, duration: 600.ms)
                      .slideX(begin: 0.3, end: 0),
                );
              },
              childCount: result.questions.length,
            ),
          ),

          // Action Buttons
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Retry Quiz Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton.icon(
                      onPressed: () => _retryQuiz(context, ref, result),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Retry Quiz'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 800.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                  
                  const SizedBox(height: 12),
                  
                  // New Quiz Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: OutlinedButton.icon(
                      onPressed: () => context.go(AppRoutes.quizGeneration),
                      icon: const Icon(Icons.add),
                      label: const Text('Generate New Quiz'),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 900.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                  
                  const SizedBox(height: 12),
                  
                  // Back to Dashboard
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: TextButton.icon(
                      onPressed: () => context.go(AppRoutes.dashboard),
                      icon: const Icon(Icons.home),
                      label: const Text('Back to Dashboard'),
                    ),
                  )
                      .animate()
                      .fadeIn(delay: 1000.ms, duration: 600.ms)
                      .slideY(begin: 0.3, end: 0),
                ],
              ),
            ),
          ),

          // Bottom spacing
          const SliverToBoxAdapter(
            child: SizedBox(height: 32),
          ),
        ],
      ),
    );
  }

  Widget _buildPerformanceMetric(
    BuildContext context,
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: color,
            size: 20,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
              Text(
                value,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 90) return AppTheme.successColor;
    if (percentage >= 70) return AppTheme.primaryColor;
    if (percentage >= 50) return AppTheme.warningColor;
    return AppTheme.errorColor;
  }

  void _shareResults(QuizResultModel result) {
    final text = '''
🎯 Quiz Results

📚 Category: ${result.category.displayName}
📊 Score: ${result.score}/${result.totalQuestions} (${result.percentage.toInt()}%)
⏱️ Time: ${result.formattedTime}
🏆 Grade: ${result.gradeString}

Generated with AI Quiz App 🚀
    ''';
    
    Share.share(text);
  }

  void _retryQuiz(BuildContext context, WidgetRef ref, QuizResultModel result) {
    // Create a new quiz with the same parameters
    final newQuiz = QuizModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: result.customTopic ?? result.category.displayName,
      category: result.category,
      difficulty: result.difficulty,
      questions: result.questions.map((q) => q.copyWith(
        userAnswer: null,
        isCorrect: null,
      )).toList(),
      createdAt: DateTime.now(),
      customTopic: result.customTopic,
    );

    // Start the quiz
    ref.read(currentQuizProvider.notifier).startQuiz(newQuiz);
    
    // Navigate to quiz play screen
    context.go(AppRoutes.quizPlay);
  }
}