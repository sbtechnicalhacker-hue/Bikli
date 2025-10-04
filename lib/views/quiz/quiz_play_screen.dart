import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_constants.dart';
import '../../widgets/option_card.dart';
import '../../widgets/custom_button.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/auth_provider.dart';

/// Quiz play screen for answering questions
class QuizPlayScreen extends ConsumerStatefulWidget {
  const QuizPlayScreen({Key? key}) : super(key: key);

  @override
  ConsumerState<QuizPlayScreen> createState() => _QuizPlayScreenState();
}

class _QuizPlayScreenState extends ConsumerState<QuizPlayScreen> {
  String? _selectedAnswer;
  bool _showAnswer = false;
  Timer? _timer;
  int _remainingSeconds = AppConstants.questionTimeSeconds;
  final List<String> _optionLabels = ['A', 'B', 'C', 'D'];

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    _remainingSeconds = AppConstants.questionTimeSeconds;
    _timer?.cancel();
    
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds > 0) {
        setState(() => _remainingSeconds--);
      } else {
        _handleTimeout();
      }
    });
  }

  void _handleTimeout() {
    if (!_showAnswer) {
      _submitAnswer();
    }
  }

  void _submitAnswer() {
    setState(() => _showAnswer = true);
    _timer?.cancel();

    final quizController = ref.read(currentQuizProvider.notifier);
    if (_selectedAnswer != null) {
      quizController.answerQuestion(_selectedAnswer!);
    }

    // Auto proceed to next question after delay
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        _nextQuestion();
      }
    });
  }

  void _nextQuestion() {
    final quizController = ref.read(currentQuizProvider.notifier);
    
    if (quizController.isCompleted) {
      _completeQuiz();
    } else {
      quizController.nextQuestion();
      setState(() {
        _selectedAnswer = null;
        _showAnswer = false;
      });
      _startTimer();
    }
  }

  Future<void> _completeQuiz() async {
    final quizController = ref.read(currentQuizProvider.notifier);
    final authService = ref.read(authServiceProvider);
    final userId = authService.currentUser?.uid;

    if (userId != null) {
      try {
        final result = await quizController.completeQuiz(userId);
        if (mounted && result != null) {
          Navigator.pushReplacementNamed(
            context,
            '/quiz-results',
            arguments: result,
          );
        }
      } catch (e) {
        _showErrorDialog(e.toString());
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Error'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/dashboard');
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final quiz = ref.watch(currentQuizProvider);

    if (quiz == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('No quiz available'),
        ),
      );
    }

    final currentQuestion = quiz.currentQuestion;
    if (currentQuestion == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('Quiz completed'),
        ),
      );
    }

    final progress = (quiz.currentQuestionIndex + 1) / quiz.questions.length;

    return WillPopScope(
      onWillPop: () async {
        return await _showExitDialog();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Question ${quiz.currentQuestionIndex + 1}/${quiz.questions.length}'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () async {
              if (await _showExitDialog()) {
                if (mounted) {
                  Navigator.pop(context);
                }
              }
            },
          ),
        ),
        body: Column(
          children: [
            // Progress bar
            LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[300],
              minHeight: 8,
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Timer
                    _buildTimer(),
                    const SizedBox(height: 24),

                    // Question
                    _buildQuestionCard(currentQuestion.question),
                    const SizedBox(height: 24),

                    // Options
                    ...List.generate(
                      currentQuestion.options.length,
                      (index) => OptionCard(
                        option: currentQuestion.options[index],
                        optionLabel: _optionLabels[index],
                        isSelected: _selectedAnswer == currentQuestion.options[index],
                        isCorrect: currentQuestion.options[index] == currentQuestion.correctAnswer,
                        showAnswer: _showAnswer,
                        onTap: () {
                          if (!_showAnswer) {
                            setState(() {
                              _selectedAnswer = currentQuestion.options[index];
                            });
                          }
                        },
                      ),
                    ),

                    // Explanation (shown after answer)
                    if (_showAnswer) ...[
                      const SizedBox(height: 16),
                      _buildExplanationCard(currentQuestion.explanation),
                    ],

                    // Submit/Next button
                    const SizedBox(height: 24),
                    if (!_showAnswer)
                      CustomButton(
                        text: 'Submit Answer',
                        onPressed: _selectedAnswer != null ? _submitAnswer : null,
                      )
                    else
                      CustomButton(
                        text: quiz.currentQuestionIndex < quiz.questions.length - 1
                            ? 'Next Question'
                            : 'Finish Quiz',
                        onPressed: _nextQuestion,
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimer() {
    final isLowTime = _remainingSeconds <= 10;
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isLowTime ? Colors.red.withOpacity(0.1) : Colors.blue.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.timer,
            color: isLowTime ? Colors.red : Colors.blue,
          ),
          const SizedBox(width: 8),
          Text(
            '$_remainingSeconds seconds',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: isLowTime ? Colors.red : Colors.blue,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionCard(String question) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(
          question,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            height: 1.4,
          ),
        ),
      ),
    );
  }

  Widget _buildExplanationCard(String explanation) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        border: Border.all(
          color: Colors.green,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: const [
              Icon(Icons.lightbulb, color: Colors.green),
              SizedBox(width: 8),
              Text(
                'Explanation',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            explanation,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _showExitDialog() async {
    return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Exit Quiz?'),
            content: const Text(
              'Your progress will be lost. Are you sure you want to exit?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Exit',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        ) ??
        false;
  }
}
