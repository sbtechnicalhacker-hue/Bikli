import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/app_theme.dart';
import '../models/quiz_result_model.dart';

class ResultSummaryCard extends StatelessWidget {
  final QuizResultModel result;

  const ResultSummaryCard({
    super.key,
    required this.result,
  });

  @override
  Widget build(BuildContext context) {
    final scoreColor = _getScoreColor(result.percentage);
    final isExcellent = result.percentage >= 90;
    final isGood = result.percentage >= 70;
    
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              scoreColor,
              scoreColor.withOpacity(0.8),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              // Congratulations message
              Text(
                _getResultMessage(result.percentage),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              )
                  .animate()
                  .fadeIn(delay: 200.ms, duration: 600.ms)
                  .slideY(begin: -0.3, end: 0),
              
              const SizedBox(height: 24),
              
              // Score circle
              Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: Colors.white,
                    width: 4,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '${result.percentage.toInt()}%',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Score',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  .animate()
                  .scale(delay: 400.ms, duration: 800.ms, curve: Curves.elasticOut),
              
              const SizedBox(height: 24),
              
              // Stats row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem(
                    context,
                    'Correct',
                    '${result.score}',
                    Icons.check_circle,
                  ),
                  _buildStatItem(
                    context,
                    'Total',
                    '${result.totalQuestions}',
                    Icons.quiz,
                  ),
                  _buildStatItem(
                    context,
                    'Grade',
                    result.gradeString,
                    Icons.grade,
                  ),
                ],
              )
                  .animate()
                  .fadeIn(delay: 600.ms, duration: 600.ms)
                  .slideY(begin: 0.3, end: 0),
              
              const SizedBox(height: 20),
              
              // Motivational message
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      _getMotivationIcon(result.percentage),
                      color: Colors.white,
                      size: 24,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getMotivationalMessage(result.percentage),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(delay: 800.ms, duration: 600.ms)
                  .slideX(begin: -0.3, end: 0),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(
    BuildContext context,
    String label,
    String value,
    IconData icon,
  ) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 24,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white.withOpacity(0.9),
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

  String _getResultMessage(double percentage) {
    if (percentage >= 90) return 'Outstanding! 🎉';
    if (percentage >= 80) return 'Excellent Work! 👏';
    if (percentage >= 70) return 'Great Job! 😊';
    if (percentage >= 60) return 'Good Effort! 👍';
    if (percentage >= 50) return 'Keep Practicing! 💪';
    return 'Don\'t Give Up! 🌟';
  }

  IconData _getMotivationIcon(double percentage) {
    if (percentage >= 90) return Icons.emoji_events;
    if (percentage >= 70) return Icons.thumb_up;
    if (percentage >= 50) return Icons.trending_up;
    return Icons.school;
  }

  String _getMotivationalMessage(double percentage) {
    if (percentage >= 90) {
      return 'You\'re a quiz master! Your knowledge is impressive.';
    } else if (percentage >= 80) {
      return 'Fantastic performance! You really know your stuff.';
    } else if (percentage >= 70) {
      return 'Well done! You have a solid understanding of the topic.';
    } else if (percentage >= 60) {
      return 'Good work! A bit more practice and you\'ll be excellent.';
    } else if (percentage >= 50) {
      return 'You\'re on the right track! Keep learning and improving.';
    } else {
      return 'Every expert was once a beginner. Keep practicing!';
    }
  }
}