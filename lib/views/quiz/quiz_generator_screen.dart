import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../constants/app_constants.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_text_field.dart';
import '../../widgets/loading_widget.dart';
import '../../providers/quiz_provider.dart';
import '../../providers/auth_provider.dart';
import '../../utils/validators.dart';

/// Quiz generation screen with customization options
class QuizGeneratorScreen extends ConsumerStatefulWidget {
  final String? initialCategory;

  const QuizGeneratorScreen({
    Key? key,
    this.initialCategory,
  }) : super(key: key);

  @override
  ConsumerState<QuizGeneratorScreen> createState() => _QuizGeneratorScreenState();
}

class _QuizGeneratorScreenState extends ConsumerState<QuizGeneratorScreen> {
  final _formKey = GlobalKey<FormState>();
  final _topicController = TextEditingController();
  
  String? _selectedCategory;
  String _selectedDifficulty = 'Medium';
  int _numberOfQuestions = AppConstants.defaultQuestions;
  bool _isGenerating = false;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory ?? AppConstants.quizCategories.first['name'];
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _generateQuiz() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isGenerating = true);

      try {
        final quizController = ref.read(currentQuizProvider.notifier);
        final geminiService = ref.read(geminiServiceProvider);

        // Initialize Gemini service if not already initialized
        if (!geminiService.isInitialized) {
          geminiService.initialize(AppConstants.geminiApiKey);
        }

        // Generate topic based on category if custom topic is not provided
        String topic = _topicController.text.trim();
        if (topic.isEmpty) {
          topic = _selectedCategory!;
        }

        await quizController.generateQuiz(
          category: _selectedCategory!,
          difficulty: _selectedDifficulty,
          topic: topic,
          numberOfQuestions: _numberOfQuestions,
        );

        if (mounted) {
          Navigator.pushNamed(context, '/quiz-play');
        }
      } catch (e) {
        if (mounted) {
          _showErrorDialog(e.toString());
        }
      } finally {
        if (mounted) {
          setState(() => _isGenerating = false);
        }
      }
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Generation Failed'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isGenerating) {
      return const Scaffold(
        body: LoadingWidget(
          message: 'Generating your quiz...\nThis may take a few moments.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Quiz'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Icon(
                Icons.auto_awesome,
                size: 64,
                color: Theme.of(context).primaryColor,
              ),
              const SizedBox(height: 16),
              Text(
                'AI-Powered Quiz',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Customize your quiz with AI',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: Colors.grey,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              // Category dropdown
              _buildLabel('Category'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: _inputDecoration(),
                items: AppConstants.quizCategories.map((category) {
                  return DropdownMenuItem(
                    value: category['name'],
                    child: Row(
                      children: [
                        Icon(category['icon'], size: 20),
                        const SizedBox(width: 12),
                        Text(category['name']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value);
                },
              ),
              const SizedBox(height: 20),

              // Custom topic
              CustomTextField(
                label: 'Custom Topic (Optional)',
                hint: 'e.g., Photosynthesis, World War II',
                controller: _topicController,
                prefixIcon: Icons.topic,
              ),
              const SizedBox(height: 20),

              // Difficulty dropdown
              _buildLabel('Difficulty Level'),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedDifficulty,
                decoration: _inputDecoration(),
                items: AppConstants.difficultyLevels.map((difficulty) {
                  return DropdownMenuItem(
                    value: difficulty,
                    child: Text(difficulty),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedDifficulty = value!);
                },
              ),
              const SizedBox(height: 20),

              // Number of questions slider
              _buildLabel('Number of Questions: $_numberOfQuestions'),
              Slider(
                value: _numberOfQuestions.toDouble(),
                min: AppConstants.minQuestions.toDouble(),
                max: AppConstants.maxQuestions.toDouble(),
                divisions: AppConstants.maxQuestions - AppConstants.minQuestions,
                label: _numberOfQuestions.toString(),
                onChanged: (value) {
                  setState(() => _numberOfQuestions = value.toInt());
                },
              ),
              const SizedBox(height: 32),

              // Generate button
              CustomButton(
                text: 'Generate Quiz',
                onPressed: _generateQuiz,
                icon: Icons.auto_awesome,
                isLoading: _isGenerating,
              ),
              const SizedBox(height: 16),

              // Info card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: Theme.of(context).primaryColor,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'AI will generate unique questions based on your preferences',
                        style: TextStyle(
                          fontSize: 14,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  InputDecoration _inputDecoration() {
    return InputDecoration(
      filled: true,
      fillColor: Theme.of(context).brightness == Brightness.dark
          ? Colors.grey[800]
          : Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 16,
      ),
    );
  }
}
