# AI Quiz App

A comprehensive Flutter educational quiz application powered by Google Gemini AI for intelligent question generation.

## Features

### 🎯 Core Functionality
- **AI-Powered Quiz Generation**: Uses Google Gemini AI to create personalized quizzes
- **Multiple Categories**: Mathematics, Science, History, Geography, General Knowledge, and Custom topics
- **Difficulty Levels**: Easy, Medium, and Hard difficulty options
- **Real-time Quiz Play**: Interactive quiz interface with timer and immediate feedback
- **Comprehensive Results**: Detailed performance analysis and question review

### 🔐 Authentication & User Management
- **Firebase Authentication**: Secure email/password authentication
- **User Profiles**: Personalized user profiles with statistics and progress tracking
- **Password Reset**: Secure password recovery functionality
- **Auto-login**: Persistent authentication state

### 📊 Progress Tracking & Analytics
- **Performance Statistics**: Track quiz completion, average scores, and time spent
- **Category Progress**: Monitor progress across different quiz categories
- **Achievement System**: Unlock badges for reaching milestones
- **Historical Data**: Review past quiz results and performance trends

### 🎨 User Experience
- **Modern UI Design**: Beautiful, responsive Material Design 3 interface
- **Dark/Light Theme**: Toggle between dark and light themes
- **Smooth Animations**: Engaging animations and transitions throughout the app
- **Sound Effects**: Audio feedback for correct/incorrect answers
- **Share Results**: Share quiz achievements with friends

### 📱 Technical Features
- **Offline Support**: Cache quizzes for offline play
- **Real-time Database**: Cloud Firestore for data synchronization
- **State Management**: Riverpod for efficient state management
- **Responsive Design**: Optimized for mobile and tablet devices
- **Clean Architecture**: Well-structured, maintainable codebase

## Technology Stack

- **Flutter 3.0+**: Cross-platform mobile development framework
- **Dart 2.17+**: Programming language
- **Google Gemini AI**: AI-powered question generation
- **Firebase Authentication**: User authentication and management
- **Cloud Firestore**: NoSQL database for data storage
- **Riverpod**: State management solution
- **Go Router**: Declarative routing
- **Material Design 3**: Modern UI components and theming

## Project Structure

```
lib/
├── config/
│   ├── app_router.dart          # Application routing configuration
│   ├── app_theme.dart           # Theme and styling configuration
│   └── firebase_options.dart    # Firebase configuration
├── models/
│   ├── user_model.dart          # User data model
│   ├── quiz_model.dart          # Quiz data model
│   ├── question_model.dart      # Question data model
│   └── quiz_result_model.dart   # Quiz result data model
├── providers/
│   ├── auth_provider.dart       # Authentication state management
│   ├── quiz_provider.dart       # Quiz state management
│   └── theme_provider.dart      # Theme state management
├── services/
│   ├── auth_service.dart        # Firebase Authentication service
│   ├── gemini_service.dart      # Google Gemini AI service
│   └── quiz_service.dart        # Quiz and Firestore service
├── views/
│   ├── auth/                    # Authentication screens
│   ├── dashboard/               # Main dashboard
│   ├── quiz/                    # Quiz-related screens
│   ├── profile/                 # User profile screens
│   └── splash/                  # Splash screen
├── widgets/                     # Reusable UI components
└── main.dart                    # Application entry point
```

## Setup Instructions

### Prerequisites
- Flutter SDK 3.0 or higher
- Dart SDK 2.17 or higher
- Android Studio / VS Code with Flutter extensions
- Firebase project setup
- Google Gemini API key

### Installation

1. **Clone the repository**
   ```bash
   git clone <repository-url>
   cd ai_quiz_app
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **Firebase Setup**
   - Create a new Firebase project at [Firebase Console](https://console.firebase.google.com/)
   - Enable Authentication with Email/Password provider
   - Create a Cloud Firestore database
   - Download `google-services.json` (Android) and `GoogleService-Info.plist` (iOS)
   - Place the files in appropriate directories:
     - `android/app/google-services.json`
     - `ios/Runner/GoogleService-Info.plist`
   - Update `lib/config/firebase_options.dart` with your Firebase configuration

4. **Gemini API Setup**
   - Get your Gemini API key from [Google AI Studio](https://makersuite.google.com/app/apikey)
   - Update the API key in `lib/services/gemini_service.dart`:
     ```dart
     static const String _apiKey = 'YOUR_GEMINI_API_KEY';
     ```

5. **Asset Setup**
   Create the following directories and add placeholder files:
   ```bash
   mkdir -p assets/images assets/sounds assets/icons
   # Add sound files for correct/incorrect answers (optional)
   ```

6. **Run the application**
   ```bash
   flutter run
   ```

## Configuration

### Firebase Collections Structure

The app uses the following Firestore collections:

#### users
```json
{
  "name": "string",
  "email": "string",
  "createdAt": "timestamp",
  "categoryProgress": {
    "mathematics": "number",
    "science": "number",
    // ... other categories
  },
  "totalQuizzesTaken": "number",
  "averageScore": "number",
  "profileImageUrl": "string (optional)"
}
```

#### quiz_results
```json
{
  "userId": "string",
  "quizId": "string",
  "category": "string",
  "difficulty": "string",
  "questions": "array",
  "score": "number",
  "totalQuestions": "number",
  "percentage": "number",
  "timeTakenSeconds": "number",
  "completedAt": "timestamp",
  "customTopic": "string (optional)"
}
```

### Gemini AI Integration

The app integrates with Google Gemini AI to generate quiz questions. The service:
- Accepts category, difficulty, and number of questions as parameters
- Generates questions in a structured JSON format
- Includes explanations for each answer
- Handles API errors gracefully with fallback mechanisms

## Features in Detail

### Quiz Generation
- Select from predefined categories or create custom topics
- Choose difficulty level (Easy, Medium, Hard)
- Specify number of questions (5-20)
- AI generates unique, relevant questions with explanations

### Quiz Play Experience
- Clean, intuitive interface with one question per screen
- 30-second timer per question with visual countdown
- Immediate feedback with correct/incorrect indicators
- Detailed explanations after each answer
- Progress tracking throughout the quiz

### Results & Analytics
- Comprehensive score breakdown with percentage and grade
- Question-by-question review with explanations
- Performance comparison across categories
- Historical progress tracking
- Achievement badges for milestones

### User Profile
- Personal statistics dashboard
- Category-wise progress visualization
- Achievement showcase
- Theme preferences and settings
- Account management options

## Customization

### Adding New Categories
1. Update the `QuizCategory` enum in `lib/models/quiz_model.dart`
2. Add corresponding icons and colors in UI components
3. Update category selection dropdowns

### Modifying Themes
- Edit `lib/config/app_theme.dart` to customize colors, fonts, and styling
- Add new color schemes or modify existing ones
- Update component themes as needed

### Extending AI Prompts
- Modify prompt templates in `lib/services/gemini_service.dart`
- Add specialized prompts for different question types
- Implement prompt optimization for better question quality

## Testing

Run tests with:
```bash
flutter test
```

For integration tests:
```bash
flutter test integration_test/
```

## Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## Support

For support and questions:
- Create an issue in the repository
- Check the documentation
- Review the code comments for implementation details

## Acknowledgments

- Google Gemini AI for intelligent question generation
- Firebase for backend services
- Flutter team for the amazing framework
- Material Design team for UI guidelines