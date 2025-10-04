import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../config/app_theme.dart';

class AnswerOptionCard extends StatelessWidget {
  final String option;
  final int index;
  final bool isSelected;
  final bool isCorrect;
  final bool showFeedback;
  final VoidCallback? onTap;

  const AnswerOptionCard({
    super.key,
    required this.option,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.showFeedback,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Color cardColor;
    Color textColor;
    IconData? icon;

    if (showFeedback) {
      if (isCorrect) {
        cardColor = AppTheme.correctAnswerColor;
        textColor = Colors.white;
        icon = Icons.check_circle;
      } else if (isSelected) {
        cardColor = AppTheme.incorrectAnswerColor;
        textColor = Colors.white;
        icon = Icons.cancel;
      } else {
        cardColor = Colors.grey[300]!;
        textColor = Colors.grey[600]!;
      }
    } else {
      if (isSelected) {
        cardColor = AppTheme.selectedAnswerColor;
        textColor = Colors.white;
      } else {
        cardColor = Theme.of(context).cardColor;
        textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
      }
    }

    return Card(
      elevation: isSelected && !showFeedback ? 8 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: isSelected && !showFeedback 
              ? AppTheme.selectedAnswerColor 
              : Colors.transparent,
          width: 2,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 300),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              // Option letter (A, B, C, D)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: showFeedback && isCorrect
                      ? Colors.white.withOpacity(0.2)
                      : (isSelected && !showFeedback)
                          ? Colors.white.withOpacity(0.2)
                          : AppTheme.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    String.fromCharCode(65 + index), // A, B, C, D
                    style: TextStyle(
                      color: showFeedback && isCorrect
                          ? Colors.white
                          : (isSelected && !showFeedback)
                              ? Colors.white
                              : AppTheme.primaryColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
              
              const SizedBox(width: 16),
              
              // Option text
              Expanded(
                child: Text(
                  option,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: textColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              
              // Feedback icon
              if (showFeedback && icon != null) ...[
                const SizedBox(width: 12),
                Icon(
                  icon,
                  color: Colors.white,
                  size: 24,
                )
                    .animate()
                    .scale(delay: 200.ms, duration: 300.ms, curve: Curves.elasticOut),
              ],
            ],
          ),
        ),
      ),
    );
  }
}