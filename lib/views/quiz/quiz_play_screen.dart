import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:audioplayers/audioplayers.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/quiz_model.dart';
import '../../models/quiz_result_model.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/answer_option_card.dart';
import '../../widgets/quiz_progress_bar.dart';

class QuizPlayScreen extends ConsumerStatefulWidget {
  final String? quizId;

  const QuizPlayScreen({super.key, this.quizId});

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen>
    with TickerProviderStateMixin {
  Timer? _questionTimer;
  int _timeRemaining = 30; // 30 seconds per question
  String? _selectedAnswer;
  bool _showFeedback = false;
  bool _isAnswered = false;
  
  late AnimationController _timerAnimationController;
  late AnimationController _feedbackAnimationController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _timerAnimationController = AnimationController(
      duration: const Duration(seconds: 30),
      vsync: this,
    );
    _feedbackAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _startQuestionTimer();
  }

  @override
  void dispose() {
    _questionTimer?.cancel();
    _timerAnimationController.dispose();
    _feedbackAnimationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _startQuestionTimer() {
    _timeRemaining = 30;
    _timerAnimationController.reset();
    _timerAnimationController.forward();
    
    _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_timeRemaining > 0 && !_isAnswered) {
        setState(() {
          _timeRemaining--;
        });
      } else {
        timer.cancel();
        if (!_isAnswered) {
          _handleTimeout();
        }
      }
    });
  }

  void _handleTimeout() {
    // Auto-select no answer (timeout)
    _handleAnswerSelection('');
  }

  Future<void> _handleAnswerSelection(String answer) async {
    if (_isAnswered) return;

    setState(() {
      _selectedAnswer = answer;
      _isAnswered = true;
      _showFeedback = true;
    });

    _questionTimer?.cancel();
    _feedbackAnimationController.forward();

    // Submit answer to quiz provider
    ref.read(currentQuizProvider.notifier).answerQuestion(answer);

    // Play sound effect
    final currentQuiz = ref.read(currentQuizProvider);
    final isCorrect = currentQuiz.currentQuestion?.correctAnswer == answer;
    
    try {
      if (isCorrect) {
        await _audioPlayer.play(AssetSource('sounds/correct.mp3'));
      } else {
        await _audioPlayer.play(AssetSource('sounds/incorrect.mp3'));
      }
    } catch (e) {
      // Ignore audio errors
    }

    // Wait for feedback display
    await Future.delayed(const Duration(seconds: 3));

    if (mounted) {
      _proceedToNext();
    }
  }

  void _proceedToNext() {
    final currentQuiz = ref.read(currentQuizProvider);
    
    if (currentQuiz.hasNextQuestion) {
      // Move to next question
      ref.read(currentQuizProvider.notifier).nextQuestion();
      _resetForNextQuestion();
    } else {
      // Quiz completed
      _completeQuiz();
    }
  }

  void _resetForNextQuestion() {
    setState(() {
      _selectedAnswer = null;
      _showFeedback = false;
      _isAnswered = false;
    });
    _feedbackAnimationController.reset();
    _startQuestionTimer();
  }

  Future<void> _completeQuiz() async {
    final currentQuiz = ref.read(currentQuizProvider);
    final currentUser = ref.read(currentUserProvider).value;
    
    if (currentQuiz.quiz != null && currentUser != null) {
      // Mark quiz as completed
      ref.read(currentQuizProvider.notifier).completeQuiz();
      
      // Create quiz result
      final result = QuizResultModel.fromQuiz(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: currentUser.id,
        quiz: currentQuiz.quiz!,
        timeTaken: currentQuiz.elapsedTime,
        completedAt: DateTime.now(),
      );

      // Save result to Firestore
      try {
        await ref.read(saveQuizResultProvider(result).future);
        
        // Update user progress
        await ref.read(authNotifierProvider.notifier).updateUserProgress(
          userId: currentUser.id,
          category: currentQuiz.quiz!.category.name,
          score: result.percentage,
        );
      } catch (e) {
        print('Error saving quiz result: $e');
      }

      // Navigate to results screen
      if (mounted) {
        context.go('${AppRoutes.quizResults}?resultId=${result.id}');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentQuiz = ref.watch(currentQuizProvider);
    
    if (currentQuiz.quiz == null) {
      return Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('No quiz data found'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => context.go(AppRoutes.dashboard),
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      );
    }

    final question = currentQuiz.currentQuestion;
    if (question == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(currentQuiz.quiz!.title),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _showExitDialog(),
        ),
        actions: [
          // Timer display
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: _timeRemaining <= 10 
                  ? AppTheme.errorColor 
                  : AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.timer, color: Colors.white, size: 16),
                const SizedBox(width: 4),
                Text(
                  _timeRemaining.toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          QuizProgressBar(
            currentQuestion: currentQuiz.currentQuestionIndex + 1,
            totalQuestions: currentQuiz.totalQuestions,
            progress: (currentQuiz.currentQuestionIndex + 1) / currentQuiz.totalQuestions,
          )
              .animate()
              .slideX(duration: 300.ms),
          
          // Timer progress bar
          LinearProgressIndicator(
            value: _timeRemaining / 30,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              _timeRemaining <= 10 ? AppTheme.errorColor : AppTheme.primaryColor,
            ),
          ),
          
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Question ${currentQuiz.currentQuestionIndex + 1}',
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            question.question,
                            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms)
                      .slideY(begin: -0.3, end: 0),
                  
                  const SizedBox(height: 24),
                  
                  // Answer options
                  Expanded(
                    child: ListView.builder(
                      itemCount: question.options.length,
                      itemBuilder: (context, index) {
                        final option = question.options[index];
                        final isSelected = _selectedAnswer == option;
                        final isCorrect = option == question.correctAnswer;
                        
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: AnswerOptionCard(
                            option: option,
                            index: index,
                            isSelected: isSelected,
                            isCorrect: isCorrect,
                            showFeedback: _showFeedback,
                            onTap: _isAnswered ? null : () => _handleAnswerSelection(option),
                          )
                              .animate()
                              .fadeIn(delay: (200 + index * 100).ms, duration: 600.ms)
                              .slideX(begin: 0.3, end: 0),
                        );
                      },
                    ),
                  ),
                  
                  // Explanation (shown after answer)
                  if (_showFeedback) ...[
                    const SizedBox(height: 16),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: AppTheme.primaryColor.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.lightbulb_outline,
                                color: AppTheme.primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Explanation',
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                  color: AppTheme.primaryColor,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            question.explanation,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    )
                        .animate(controller: _feedbackAnimationController)
                        .fadeIn(duration: 300.ms)
                        .slideY(begin: 0.3, end: 0),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showExitDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exit Quiz?'),
        content: const Text(
          'Are you sure you want to exit? Your progress will be lost.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(currentQuizProvider.notifier).resetQuiz();
              context.go(AppRoutes.dashboard);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.errorColor,
            ),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }
}