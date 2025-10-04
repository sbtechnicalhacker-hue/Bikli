import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/quiz_model.dart';

class CategoryCard extends StatelessWidget {
  final QuizCategory category;
  final double progress;
  final VoidCallback onTap;

  const CategoryCard({
    super.key,
    required this.category,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: _getCategoryColors(category, isDark),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Category icon and progress
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Text(
                        category.icon,
                        style: const TextStyle(fontSize: 24),
                      ),
                    ),
                  ),
                  CircularProgressIndicator(
                    value: progress / 100,
                    backgroundColor: Colors.white.withOpacity(0.3),
                    valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    strokeWidth: 3,
                  ),
                ],
              ),
              
              const Spacer(),
              
              // Category name
              Text(
                category.displayName,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              
              const SizedBox(height: 4),
              
              // Progress text
              Text(
                progress > 0 ? '${progress.toInt()}% completed' : 'Start learning',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.white.withOpacity(0.9),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Color> _getCategoryColors(QuizCategory category, bool isDark) {
    switch (category) {
      case QuizCategory.mathematics:
        return [
          const Color(0xFF3B82F6),
          const Color(0xFF1E40AF),
        ];
      case QuizCategory.science:
        return [
          const Color(0xFF10B981),
          const Color(0xFF047857),
        ];
      case QuizCategory.history:
        return [
          const Color(0xFFF59E0B),
          const Color(0xFFD97706),
        ];
      case QuizCategory.geography:
        return [
          const Color(0xFF8B5CF6),
          const Color(0xFF7C3AED),
        ];
      case QuizCategory.generalKnowledge:
        return [
          const Color(0xFFEF4444),
          const Color(0xFFDC2626),
        ];
      case QuizCategory.custom:
        return [
          const Color(0xFF6B7280),
          const Color(0xFF4B5563),
        ];
    }
  }
}