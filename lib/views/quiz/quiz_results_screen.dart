import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../../constants/app_constants.dart';
import '../../models/quiz_result_model.dart';
import '../../widgets/custom_button.dart';

/// Results screen showing quiz performance
class QuizResultsScreen extends StatelessWidget {
  final QuizResultModel result;

  const QuizResultsScreen({
    Key? key,
    required this.result,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushReplacementNamed(context, '/dashboard');
        return false;
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Quiz Results'),
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pushReplacementNamed(context, '/dashboard');
            },
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () => _shareResults(context),
            ),
          ],
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Score card
              _buildScoreCard(context),
              const SizedBox(height: 24),

              // Performance summary
              _buildPerformanceSummary(context),
              const SizedBox(height: 24),

              // Questions review
              _buildQuestionsReview(context),
              const SizedBox(height: 24),

              // Action buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'New Quiz',
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/quiz-generator');
                      },
                      icon: Icons.add,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: CustomButton(
                      text: 'Dashboard',
                      onPressed: () {
                        Navigator.pushReplacementNamed(context, '/dashboard');
                      },
                      backgroundColor: Colors.grey[600],
                      icon: Icons.home,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreCard(BuildContext context) {
    final scoreColor = _getScoreColor(result.percentageScore);

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.largeRadius),
      ),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppConstants.largeRadius),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scoreColor.withOpacity(0.8),
              scoreColor,
            ],
          ),
        ),
        child: Column(
          children: [
            const Icon(
              Icons.emoji_events,
              size: 64,
              color: Colors.white,
            ),
            const SizedBox(height: 16),
            Text(
              _getPerformanceText(result.percentageScore),
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${result.score}/${result.totalQuestions}',
              style: const TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${result.percentageScore.toStringAsFixed(1)}%',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w600,
                color: Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceSummary(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quiz Details',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildDetailRow(Icons.category, 'Category', result.category),
            _buildDetailRow(Icons.topic, 'Topic', result.topic),
            _buildDetailRow(Icons.speed, 'Difficulty', result.difficulty),
            _buildDetailRow(
              Icons.check_circle,
              'Correct Answers',
              '${result.score}',
            ),
            _buildDetailRow(
              Icons.cancel,
              'Wrong Answers',
              '${result.totalQuestions - result.score}',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.grey[600]),
          const SizedBox(width: 12),
          Text(
            '$label:',
            style: const TextStyle(
              fontSize: 14,
              color: Colors.grey,
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionsReview(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Questions Review',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 16),
        ...List.generate(
          result.questions.length,
          (index) => _buildQuestionReviewCard(
            context,
            index + 1,
            result.questions[index],
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionReviewCard(
    BuildContext context,
    int questionNumber,
    Map<String, dynamic> questionData,
  ) {
    final userAnswer = questionData['user_answer'] as String?;
    final correctAnswer = questionData['correct_answer'] as String;
    final isCorrect = userAnswer == correctAnswer;

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question number and status
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  backgroundColor: isCorrect ? Colors.green : Colors.red,
                  child: Text(
                    '$questionNumber',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    questionData['question'],
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? Colors.green : Colors.red,
                ),
              ],
            ),
            const SizedBox(height: 12),

            // User's answer
            if (userAnswer != null) ...[
              _buildAnswerRow(
                'Your Answer:',
                userAnswer,
                isCorrect ? Colors.green : Colors.red,
              ),
              const SizedBox(height: 8),
            ],

            // Correct answer
            if (!isCorrect) ...[
              _buildAnswerRow(
                'Correct Answer:',
                correctAnswer,
                Colors.green,
              ),
              const SizedBox(height: 8),
            ],

            // Explanation
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                borderRadius: BorderRadius.circular(AppConstants.smallRadius),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.lightbulb, size: 16, color: Colors.blue),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      questionData['explanation'],
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerRow(String label, String answer, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: color,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            answer,
            style: TextStyle(
              fontSize: 14,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.orange;
    return Colors.red;
  }

  String _getPerformanceText(double percentage) {
    if (percentage >= 90) return 'Excellent!';
    if (percentage >= 80) return 'Great Job!';
    if (percentage >= 70) return 'Good!';
    if (percentage >= 60) return 'Not Bad!';
    return 'Keep Trying!';
  }

  void _shareResults(BuildContext context) {
    final text = '''
🎯 Quiz Results - ${AppConstants.appName}

Category: ${result.category}
Topic: ${result.topic}
Score: ${result.score}/${result.totalQuestions} (${result.percentageScore.toStringAsFixed(1)}%)
Difficulty: ${result.difficulty}

${_getPerformanceText(result.percentageScore)}
''';

    Share.share(text);
  }
}
