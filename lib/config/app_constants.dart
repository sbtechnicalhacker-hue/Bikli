class AppConstants {
  // App Information
  static const String appName = 'AI Quiz App';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Learn, Challenge, Excel with AI-powered quizzes';
  
  // Quiz Configuration
  static const int minQuestionsPerQuiz = 5;
  static const int maxQuestionsPerQuiz = 20;
  static const int defaultQuestionsPerQuiz = 10;
  static const int questionTimeLimit = 30; // seconds
  
  // API Configuration
  static const int apiTimeoutDuration = 30; // seconds
  static const int maxRetryAttempts = 3;
  
  // Storage Keys
  static const String themePreferenceKey = 'theme_mode';
  static const String userPreferencesKey = 'user_preferences';
  static const String offlineQuizzesKey = 'offline_quizzes';
  
  // Validation Rules
  static const int minPasswordLength = 6;
  static const int maxNameLength = 50;
  static const int maxTopicLength = 100;
  
  // Achievement Thresholds
  static const int firstQuizThreshold = 1;
  static const int quizMasterThreshold = 10;
  static const int perfectScoreThreshold = 90;
  static const int speedDemonTimeLimit = 300; // 5 minutes in seconds
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardBorderRadius = 12.0;
  static const double buttonBorderRadius = 8.0;
  
  // Animation Durations
  static const int shortAnimationDuration = 300; // milliseconds
  static const int mediumAnimationDuration = 600; // milliseconds
  static const int longAnimationDuration = 1000; // milliseconds
  
  // Error Messages
  static const String networkErrorMessage = 'Please check your internet connection and try again.';
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  static const String authErrorMessage = 'Authentication failed. Please try again.';
  static const String quizGenerationErrorMessage = 'Failed to generate quiz. Please try again.';
  
  // Success Messages
  static const String quizCompletedMessage = 'Quiz completed successfully!';
  static const String profileUpdatedMessage = 'Profile updated successfully!';
  static const String passwordResetMessage = 'Password reset email sent successfully!';
}