import 'package:flutter/material.dart';
import '../constants/app_constants.dart';

/// Option card widget for quiz options
class OptionCard extends StatelessWidget {
  final String option;
  final String optionLabel;
  final bool isSelected;
  final bool isCorrect;
  final bool showAnswer;
  final VoidCallback onTap;

  const OptionCard({
    Key? key,
    required this.option,
    required this.optionLabel,
    required this.isSelected,
    required this.isCorrect,
    required this.showAnswer,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color borderColor;
    Color textColor;

    if (showAnswer) {
      if (isCorrect) {
        backgroundColor = Colors.green.withOpacity(0.1);
        borderColor = Colors.green;
        textColor = Colors.green;
      } else if (isSelected && !isCorrect) {
        backgroundColor = Colors.red.withOpacity(0.1);
        borderColor = Colors.red;
        textColor = Colors.red;
      } else {
        backgroundColor = Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]!
            : Colors.grey[100]!;
        borderColor = Colors.transparent;
        textColor = Theme.of(context).textTheme.bodyLarge!.color!;
      }
    } else {
      if (isSelected) {
        backgroundColor = Theme.of(context).primaryColor.withOpacity(0.1);
        borderColor = Theme.of(context).primaryColor;
        textColor = Theme.of(context).primaryColor;
      } else {
        backgroundColor = Theme.of(context).brightness == Brightness.dark
            ? Colors.grey[800]!
            : Colors.grey[100]!;
        borderColor = Colors.transparent;
        textColor = Theme.of(context).textTheme.bodyLarge!.color!;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: showAnswer ? null : onTap,
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        child: AnimatedContainer(
          duration: AppConstants.shortAnimation,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
            border: Border.all(
              color: borderColor,
              width: 2,
            ),
          ),
          child: Row(
            children: [
              // Option label (A, B, C, D)
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: borderColor == Colors.transparent
                      ? Colors.grey.withOpacity(0.3)
                      : borderColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                ),
                child: Center(
                  child: Text(
                    optionLabel,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              
              // Option text
              Expanded(
                child: Text(
                  option,
                  style: TextStyle(
                    fontSize: 16,
                    color: textColor,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                  ),
                ),
              ),
              
              // Check/Cross icon when answer is shown
              if (showAnswer && (isCorrect || (isSelected && !isCorrect))) ...[
                const SizedBox(width: 8),
                Icon(
                  isCorrect ? Icons.check_circle : Icons.cancel,
                  color: isCorrect ? Colors.green : Colors.red,
                  size: 24,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
