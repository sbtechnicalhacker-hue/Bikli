import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../config/app_router.dart';
import '../../config/app_theme.dart';
import '../../models/quiz_model.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_button.dart';

class QuizGenerationScreen extends ConsumerStatefulWidget {
  const QuizGenerationScreen({super.key});

  @override
  ConsumerState<QuizGenerationScreen> createState() => _QuizGenerationScreenState();
}

class _QuizGenerationScreenState extends ConsumerState<QuizGenerationScreen> {
  final _formKey = GlobalKey<FormState>();
  final _customTopicController = TextEditingController();
  
  QuizCategory _selectedCategory = QuizCategory.mathematics;
  QuizDifficulty _selectedDifficulty = QuizDifficulty.medium;
  int _numberOfQuestions = 10;

  @override
  void initState() {
    super.initState();
    // Check if category is pre-selected from route
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final categoryName = GoRouterState.of(context).uri.queryParameters['category'];
      if (categoryName != null) {
        final category = QuizCategory.values
            .where((cat) => cat.name == categoryName)
            .isNotEmpty
            ? QuizCategory.values.where((cat) => cat.name == categoryName).first
            : null;
        if (category != null) {
          setState(() {
            _selectedCategory = category;
          });
        }
      }
    });
  }

  @override
  void dispose() {
    _customTopicController.dispose();
    super.dispose();
  }

  Future<void> _generateQuiz() async {
    if (!_formKey.currentState!.validate()) return;

    final customTopic = _selectedCategory == QuizCategory.custom 
        ? _customTopicController.text.trim()
        : null;

    // Generate quiz using Gemini API
    await ref.read(quizGenerationProvider.notifier).generateQuiz(
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      numberOfQuestions: _numberOfQuestions,
      customTopic: customTopic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final generationState = ref.watch(quizGenerationProvider);
    final currentUser = ref.watch(currentUserProvider);

    // Listen for generation completion
    ref.listen<QuizGenerationState>(quizGenerationProvider, (previous, next) {
      if (next.questions.isNotEmpty && !next.isLoading) {
        _navigateToQuiz(next.questions);
      }
      
      if (next.error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: AppTheme.errorColor,
          ),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Generate Quiz'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Header
                Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: AppTheme.primaryGradient,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Icon(
                        Icons.auto_awesome,
                        size: 40,
                        color: Colors.white,
                      ),
                    )
                        .animate()
                        .scale(duration: 600.ms, curve: Curves.elasticOut),
                    
                    const SizedBox(height: 24),
                    
                    Text(
                      'AI Quiz Generator',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    )
                        .animate()
                        .fadeIn(delay: 200.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                    
                    const SizedBox(height: 8),
                    
                    Text(
                      'Create personalized quizzes with AI',
                      style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    )
                        .animate()
                        .fadeIn(delay: 400.ms, duration: 600.ms)
                        .slideY(begin: 0.3, end: 0),
                  ],
                ),
                
                const SizedBox(height: 40),
                
                // Category Selection
                Text(
                  'Category',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<QuizCategory>(
                      value: _selectedCategory,
                      isExpanded: true,
                      items: QuizCategory.values.map((category) {
                        return DropdownMenuItem(
                          value: category,
                          child: Row(
                            children: [
                              Text(
                                category.icon,
                                style: const TextStyle(fontSize: 20),
                              ),
                              const SizedBox(width: 12),
                              Text(category.displayName),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedCategory = value;
                          });
                        }
                      },
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 600.ms, duration: 600.ms)
                    .slideX(begin: -0.3, end: 0),
                
                const SizedBox(height: 20),
                
                // Custom Topic (if custom category selected)
                if (_selectedCategory == QuizCategory.custom) ...[
                  CustomTextField(
                    controller: _customTopicController,
                    label: 'Custom Topic',
                    hint: 'Enter your custom topic (e.g., "Flutter Development")',
                    prefixIcon: Icons.topic,
                    validator: (value) {
                      if (_selectedCategory == QuizCategory.custom &&
                          (value == null || value.trim().isEmpty)) {
                        return 'Please enter a custom topic';
                      }
                      return null;
                    },
                  )
                      .animate()
                      .fadeIn(delay: 700.ms, duration: 600.ms)
                      .slideX(begin: -0.3, end: 0),
                  
                  const SizedBox(height: 20),
                ],
                
                // Difficulty Selection
                Text(
                  'Difficulty Level',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey[300]!),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<QuizDifficulty>(
                      value: _selectedDifficulty,
                      isExpanded: true,
                      items: QuizDifficulty.values.map((difficulty) {
                        return DropdownMenuItem(
                          value: difficulty,
                          child: Row(
                            children: [
                              Icon(
                                _getDifficultyIcon(difficulty),
                                color: _getDifficultyColor(difficulty),
                              ),
                              const SizedBox(width: 12),
                              Text(difficulty.displayName),
                            ],
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedDifficulty = value;
                          });
                        }
                      },
                    ),
                  ),
                )
                    .animate()
                    .fadeIn(delay: 800.ms, duration: 600.ms)
                    .slideX(begin: -0.3, end: 0),
                
                const SizedBox(height: 20),
                
                // Number of Questions
                Text(
                  'Number of Questions: $_numberOfQuestions',
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Slider(
                  value: _numberOfQuestions.toDouble(),
                  min: 5,
                  max: 20,
                  divisions: 15,
                  label: _numberOfQuestions.toString(),
                  onChanged: (value) {
                    setState(() {
                      _numberOfQuestions = value.toInt();
                    });
                  },
                )
                    .animate()
                    .fadeIn(delay: 900.ms, duration: 600.ms)
                    .slideX(begin: -0.3, end: 0),
                
                const SizedBox(height: 40),
                
                // Generate Button
                LoadingButton(
                  onPressed: _generateQuiz,
                  isLoading: generationState.isLoading,
                  text: 'Generate Quiz with AI',
                  icon: Icons.auto_awesome,
                )
                    .animate()
                    .fadeIn(delay: 1000.ms, duration: 600.ms)
                    .slideY(begin: 0.3, end: 0),
                
                const SizedBox(height: 24),
                
                // Info card
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppTheme.primaryColor.withOpacity(0.2),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: AppTheme.primaryColor,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'AI will generate unique questions based on your selected category and difficulty level.',
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppTheme.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                )
                    .animate()
                    .fadeIn(delay: 1100.ms, duration: 600.ms),
                
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getDifficultyIcon(QuizDifficulty difficulty) {
    switch (difficulty) {
      case QuizDifficulty.easy:
        return Icons.sentiment_satisfied;
      case QuizDifficulty.medium:
        return Icons.sentiment_neutral;
      case QuizDifficulty.hard:
        return Icons.sentiment_very_dissatisfied;
    }
  }

  Color _getDifficultyColor(QuizDifficulty difficulty) {
    switch (difficulty) {
      case QuizDifficulty.easy:
        return AppTheme.successColor;
      case QuizDifficulty.medium:
        return AppTheme.warningColor;
      case QuizDifficulty.hard:
        return AppTheme.errorColor;
    }
  }

  void _navigateToQuiz(List<QuestionModel> questions) {
    // Create a quiz model
    final quiz = QuizModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: _selectedCategory == QuizCategory.custom
          ? _customTopicController.text.trim()
          : _selectedCategory.displayName,
      category: _selectedCategory,
      difficulty: _selectedDifficulty,
      questions: questions,
      createdAt: DateTime.now(),
      customTopic: _selectedCategory == QuizCategory.custom
          ? _customTopicController.text.trim()
          : null,
    );

    // Start the quiz
    ref.read(currentQuizProvider.notifier).startQuiz(quiz);
    
    // Navigate to quiz play screen
    context.push(AppRoutes.quizPlay);
  }
}