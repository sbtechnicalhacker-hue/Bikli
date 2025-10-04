# AI Quiz App - Flutter Educational Quiz Application

A comprehensive Flutter educational quiz application with AI-powered question generation using Google Gemini API, Firebase Authentication, and Cloud Firestore for data storage.

## Features

### 🎯 Core Features
- **AI-Powered Quiz Generation**: Generate custom quizzes using Google Gemini API
- **Firebase Authentication**: Secure email/password authentication with auto-login
- **Cloud Firestore Integration**: Store user data, quiz results, and progress
- **Multiple Quiz Categories**: Mathematics, Science, History, Geography, General Knowledge, and Custom
- **Difficulty Levels**: Easy, Medium, and Hard difficulty options
- **Real-time Timer**: 30-second countdown for each question
- **Interactive Quiz Play**: Multiple choice questions with instant feedback
- **Detailed Results**: Comprehensive results with explanations
- **User Statistics**: Track progress, average scores, and best categories
- **Progress Charts**: Visual representation of performance over time
- **Dark/Light Theme**: Toggle between dark and light themes
- **Share Results**: Share quiz results with friends

### 📱 Screens
1. **Authentication**
   - Beautiful login screen with email/password
   - Signup screen with validation
   - Password reset functionality

2. **Dashboard**
   - Grid view of quiz categories
   - Progress indicators for each category
   - User profile and logout options
   - Theme toggle

3. **Quiz Generator**
   - Category selection dropdown
   - Difficulty level selection
   - Custom topic input
   - Questions slider (5-20 questions)
   - AI-powered generation

4. **Quiz Play**
   - One question at a time
   - Timer countdown
   - Option selection with feedback
   - Progress bar
   - Explanations after each answer

5. **Results**
   - Final score display
   - Performance summary
   - Question-by-question review
   - Share functionality
   - Retry or new quiz options

6. **Profile**
   - User statistics
   - Progress charts
   - Recent quiz history
   - Account management

## Technology Stack

- **Flutter**: 3.0+
- **Dart**: 2.17+
- **State Management**: Riverpod
- **Backend**: Firebase (Authentication, Firestore)
- **AI**: Google Gemini API
- **Charts**: fl_chart
- **UI**: Material Design 3

## Project Structure

```
lib/
├── constants/
│   └── app_constants.dart          # App-wide constants
├── models/
│   ├── user_model.dart            # User data model
│   ├── question_model.dart        # Question data model
│   ├── quiz_model.dart            # Quiz data model
│   └── quiz_result_model.dart     # Quiz result model
├── providers/
│   ├── auth_provider.dart         # Authentication state management
│   ├── quiz_provider.dart         # Quiz state management
│   └── theme_provider.dart        # Theme state management
├── services/
│   ├── auth_service.dart          # Firebase Authentication service
│   ├── firestore_service.dart     # Cloud Firestore service
│   └── gemini_service.dart        # Google Gemini API service
├── utils/
│   └── validators.dart            # Form validation utilities
├── views/
│   ├── auth/
│   │   ├── login_screen.dart      # Login screen
│   │   └── signup_screen.dart     # Signup screen
│   ├── dashboard/
│   │   └── dashboard_screen.dart  # Main dashboard
│   ├── quiz/
│   │   ├── quiz_generator_screen.dart  # Quiz generation
│   │   ├── quiz_play_screen.dart       # Quiz play
│   │   └── quiz_results_screen.dart    # Results display
│   └── profile/
│       └── profile_screen.dart    # User profile
├── widgets/
│   ├── category_card.dart         # Category card widget
│   ├── custom_button.dart         # Custom button widget
│   ├── custom_text_field.dart     # Custom text field widget
│   ├── error_widget.dart          # Error display widget
│   ├── loading_widget.dart        # Loading indicator widget
│   └── option_card.dart           # Quiz option card widget
├── firebase_options.dart          # Firebase configuration
└── main.dart                      # App entry point
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 2.17 or higher
- Firebase account
- Google Gemini API key

### 1. Clone the Repository
```bash
git clone <repository-url>
cd ai_quiz_app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Firebase Setup

#### Create Firebase Project
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project
3. Enable Authentication (Email/Password)
4. Create Firestore Database
5. Set Firestore rules:

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Users collection
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Quiz results collection
    match /quiz_results/{resultId} {
      allow read, write: if request.auth != null;
    }
    
    // User progress collection
    match /user_progress/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    
    // Cached quizzes collection
    match /cached_quizzes/{quizId} {
      allow read, write: if request.auth != null;
    }
  }
}
```

#### Configure Firebase for Flutter

**Option 1: Using FlutterFire CLI (Recommended)**
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

**Option 2: Manual Configuration**
1. Download `google-services.json` for Android and place in `android/app/`
2. Download `GoogleService-Info.plist` for iOS and place in `ios/Runner/`
3. Update `lib/firebase_options.dart` with your Firebase configuration

### 4. Google Gemini API Setup

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Generate an API key
3. Update `lib/constants/app_constants.dart`:
```dart
static const String geminiApiKey = 'YOUR_GEMINI_API_KEY_HERE';
```

### 5. Android Configuration

Update `android/app/build.gradle`:
```gradle
android {
    defaultConfig {
        minSdkVersion 21  // Minimum SDK for Firebase
    }
}
```

Add to `android/build.gradle`:
```gradle
dependencies {
    classpath 'com.google.gms:google-services:4.3.15'
}
```

Add to `android/app/build.gradle`:
```gradle
apply plugin: 'com.google.gms.google-services'
```

### 6. iOS Configuration

Update `ios/Podfile`:
```ruby
platform :ios, '12.0'
```

### 7. Run the App

```bash
# Run on Android
flutter run

# Run on iOS
flutter run -d ios

# Run on web
flutter run -d chrome
```

## Configuration

### Update App Constants
Edit `lib/constants/app_constants.dart` to customize:
- Quiz categories
- Difficulty levels
- Question limits
- Timer duration
- App branding

### Theme Customization
Edit `lib/main.dart` to customize:
- Color schemes
- Typography
- Component styles

## Usage

### 1. Sign Up / Login
- Create an account with email and password
- Or login with existing credentials

### 2. Choose Category
- Select from predefined categories
- Or choose custom category

### 3. Generate Quiz
- Select difficulty level
- Choose number of questions (5-20)
- Optionally enter custom topic
- Let AI generate unique questions

### 4. Take Quiz
- Answer questions within 30 seconds each
- Get instant feedback
- View explanations

### 5. View Results
- See final score and performance
- Review all questions and answers
- Share results with friends

### 6. Track Progress
- View statistics in profile
- Monitor progress over time
- Identify best categories

## API Integration

### Gemini API Prompt Structure
```
Generate a quiz with {number} questions about {topic} at {difficulty} level.
Format each question as JSON with:
- question: string
- options: list of 4 strings
- correct_answer: string
- explanation: string
Return only valid JSON array.
```

### Firebase Collections

**users/**
- Document ID: User ID
- Fields: name, email, createdAt, statistics

**quiz_results/**
- Document ID: Auto-generated
- Fields: userId, category, topic, difficulty, score, totalQuestions, percentageScore, timestamp, questions

**user_progress/**
- Document ID: User ID
- Fields: categories (map), lastUpdated

**cached_quizzes/**
- Document ID: userId_quizId
- Fields: Quiz data for offline use

## Features Implementation

### State Management (Riverpod)
- Providers for auth, quiz, and theme state
- Reactive UI updates
- Efficient state sharing

### Error Handling
- Try-catch blocks throughout
- User-friendly error messages
- Fallback mechanisms

### Loading States
- Spinners during async operations
- Progress indicators
- Skeleton screens

### Responsive Design
- Adaptive layouts
- Mobile and tablet support
- Portrait and landscape modes

### Animations
- Smooth transitions
- Micro-interactions
- Progress animations

## Troubleshooting

### Firebase Connection Issues
- Verify `google-services.json` / `GoogleService-Info.plist` are in correct locations
- Check Firebase project configuration
- Ensure internet connection

### Gemini API Errors
- Verify API key is correct
- Check API quota limits
- Ensure proper error handling

### Build Errors
- Run `flutter clean`
- Run `flutter pub get`
- Update dependencies

## Performance Optimization

- Cached quiz data for offline use
- Lazy loading of widgets
- Efficient state management
- Optimized Firebase queries

## Security Considerations

- Firestore security rules implemented
- Password validation
- Email verification recommended
- API key should be secured (use environment variables in production)

## Future Enhancements

- [ ] Social authentication (Google, Apple)
- [ ] Multiplayer quiz mode
- [ ] Leaderboards
- [ ] Push notifications
- [ ] Offline mode with cached quizzes
- [ ] Voice-based questions
- [ ] Image-based questions
- [ ] Quiz creation by users
- [ ] Achievement badges
- [ ] Sound effects

## Contributing

Contributions are welcome! Please follow these steps:
1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a pull request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues and questions:
- Create an issue on GitHub
- Email: support@example.com

## Acknowledgments

- Flutter team for the amazing framework
- Google for Firebase and Gemini API
- Riverpod for state management
- fl_chart for beautiful charts

---

Made with ❤️ using Flutter
