import 'package:flutter/material.dart';

/// Application constants
class AppConstants {
  // Quiz categories
  static const List<Map<String, dynamic>> quizCategories = [
    {
      'name': 'Mathematics',
      'icon': Icons.calculate,
      'color': Color(0xFF4CAF50),
    },
    {
      'name': 'Science',
      'icon': Icons.science,
      'color': Color(0xFF2196F3),
    },
    {
      'name': 'History',
      'icon': Icons.history_edu,
      'color': Color(0xFFFF9800),
    },
    {
      'name': 'Geography',
      'icon': Icons.public,
      'color': Color(0xFF9C27B0),
    },
    {
      'name': 'General Knowledge',
      'icon': Icons.lightbulb,
      'color': Color(0xFFF44336),
    },
    {
      'name': 'Custom',
      'icon': Icons.edit,
      'color': Color(0xFF607D8B),
    },
  ];

  // Difficulty levels
  static const List<String> difficultyLevels = [
    'Easy',
    'Medium',
    'Hard',
  ];

  // Quiz settings
  static const int minQuestions = 5;
  static const int maxQuestions = 20;
  static const int defaultQuestions = 10;
  static const int questionTimeSeconds = 30;

  // API Configuration
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';
  
  // App info
  static const String appName = 'AI Quiz App';
  static const String appVersion = '1.0.0';

  // Animation durations
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);

  // Spacing
  static const double smallSpacing = 8.0;
  static const double mediumSpacing = 16.0;
  static const double largeSpacing = 24.0;
  static const double extraLargeSpacing = 32.0;

  // Border radius
  static const double smallRadius = 8.0;
  static const double mediumRadius = 12.0;
  static const double largeRadius = 16.0;
  static const double extraLargeRadius = 24.0;
}
