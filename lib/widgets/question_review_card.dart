import 'package:flutter/material.dart';
import '../config/app_theme.dart';
import '../models/question_model.dart';

class QuestionReviewCard extends StatelessWidget {
  final QuestionModel question;
  final int questionNumber;

  const QuestionReviewCard({
    super.key,
    required this.question,
    required this.questionNumber,
  });

  @override
  Widget build(BuildContext context) {
    final isCorrect = question.isCorrect ?? false;
    final wasAnswered = question.userAnswer != null && question.userAnswer!.isNotEmpty;
    
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Question header
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question number
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: isCorrect 
                        ? AppTheme.successColor 
                        : wasAnswered 
                            ? AppTheme.errorColor 
                            : Colors.grey[400],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      questionNumber.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(width: 12),
                
                // Status icon and text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            isCorrect 
                                ? Icons.check_circle 
                                : wasAnswered 
                                    ? Icons.cancel 
                                    : Icons.access_time,
                            color: isCorrect 
                                ? AppTheme.successColor 
                                : wasAnswered 
                                    ? AppTheme.errorColor 
                                    : Colors.grey[400],
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            isCorrect 
                                ? 'Correct' 
                                : wasAnswered 
                                    ? 'Incorrect' 
                                    : 'Not Answered',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: isCorrect 
                                  ? AppTheme.successColor 
                                  : wasAnswered 
                                      ? AppTheme.errorColor 
                                      : Colors.grey[600],
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Question text
            Text(
              question.question,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Answer options
            ...question.options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              final isUserAnswer = option == question.userAnswer;
              final isCorrectAnswer = option == question.correctAnswer;
              
              Color backgroundColor;
              Color textColor;
              IconData? icon;
              
              if (isCorrectAnswer) {
                backgroundColor = AppTheme.successColor.withOpacity(0.1);
                textColor = AppTheme.successColor;
                icon = Icons.check_circle;
              } else if (isUserAnswer && !isCorrectAnswer) {
                backgroundColor = AppTheme.errorColor.withOpacity(0.1);
                textColor = AppTheme.errorColor;
                icon = Icons.cancel;
              } else {
                backgroundColor = Colors.grey[100]!;
                textColor = Colors.grey[700]!;
              }
              
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isCorrectAnswer 
                        ? AppTheme.successColor 
                        : isUserAnswer 
                            ? AppTheme.errorColor 
                            : Colors.transparent,
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    // Option letter
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: textColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Center(
                        child: Text(
                          String.fromCharCode(65 + index), // A, B, C, D
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: 12),
                    
                    // Option text
                    Expanded(
                      child: Text(
                        option,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: textColor,
                          fontWeight: isCorrectAnswer || isUserAnswer 
                              ? FontWeight.w600 
                              : FontWeight.normal,
                        ),
                      ),
                    ),
                    
                    // Status icon
                    if (icon != null) ...[
                      const SizedBox(width: 8),
                      Icon(
                        icon,
                        color: textColor,
                        size: 18,
                      ),
                    ],
                  ],
                ),
              );
            }).toList(),
            
            const SizedBox(height: 16),
            
            // Explanation
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.05),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.1),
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
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Explanation',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          color: AppTheme.primaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    question.explanation,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[700],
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
}