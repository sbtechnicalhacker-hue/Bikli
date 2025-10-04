# AI Quiz App - Quick Reference Guide

## 🚀 Quick Start

```bash
# 1. Get dependencies
flutter pub get

# 2. Configure Firebase
flutterfire configure

# 3. Add Gemini API key
# Edit lib/constants/app_constants.dart
static const String geminiApiKey = 'YOUR_KEY_HERE';

# 4. Run app
flutter run
```

## 📁 Project Structure

```
lib/
├── constants/        # App constants and configuration
├── models/          # Data models
├── providers/       # Riverpod state management
├── services/        # API and Firebase services
├── utils/           # Utility functions
├── views/           # All screens
├── widgets/         # Reusable UI components
└── main.dart        # App entry point
```

## 🔑 Key Files

| File | Purpose |
|------|---------|
| `main.dart` | App initialization and routing |
| `app_constants.dart` | Configuration values |
| `auth_service.dart` | Firebase Authentication |
| `gemini_service.dart` | AI quiz generation |
| `firestore_service.dart` | Database operations |

## 🎨 Main Screens

1. **LoginScreen** → `/login`
2. **SignupScreen** → `/signup`
3. **DashboardScreen** → `/dashboard`
4. **QuizGeneratorScreen** → `/quiz-generator`
5. **QuizPlayScreen** → `/quiz-play`
6. **QuizResultsScreen** → `/quiz-results`
7. **ProfileScreen** → `/profile`

## 🔧 Common Tasks

### Add New Quiz Category

**lib/constants/app_constants.dart:**
```dart
static const List<Map<String, dynamic>> quizCategories = [
  // ... existing categories
  {
    'name': 'Technology',
    'icon': Icons.computer,
    'color': Color(0xFF00BCD4),
  },
];
```

### Change Theme Colors

**lib/main.dart:**
```dart
colorScheme: ColorScheme.fromSeed(
  seedColor: const Color(0xFFYOUR_COLOR),
  brightness: Brightness.light,
),
```

### Update Question Timer

**lib/constants/app_constants.dart:**
```dart
static const int questionTimeSeconds = 30; // Change this
```

### Modify Question Range

**lib/constants/app_constants.dart:**
```dart
static const int minQuestions = 5;
static const int maxQuestions = 20;
```

## 🔐 Firebase Collections

### users/
```dart
{
  'name': String,
  'email': String,
  'createdAt': String (ISO 8601),
  'statistics': Map<String, dynamic>
}
```

### quiz_results/
```dart
{
  'userId': String,
  'category': String,
  'topic': String,
  'difficulty': String,
  'score': int,
  'totalQuestions': int,
  'percentageScore': double,
  'timestamp': String (ISO 8601),
  'questions': List<Map>
}
```

### user_progress/
```dart
{
  'categories': Map<String, double>,
  'lastUpdated': String (ISO 8601)
}
```

## 🤖 Gemini API Usage

### Generate Quiz
```dart
final questions = await geminiService.generateQuiz(
  topic: 'World History',
  difficulty: 'Medium',
  numberOfQuestions: 10,
);
```

### Initialize Service
```dart
geminiService.initialize(AppConstants.geminiApiKey);
```

## 🎯 State Management (Riverpod)

### Read Provider
```dart
final user = ref.watch(currentUserProvider);
```

### Update State
```dart
ref.read(authControllerProvider.notifier).signIn(...);
```

### Refresh Data
```dart
ref.invalidate(currentUserProvider);
```

## 🚨 Error Handling

### Try-Catch Pattern
```dart
try {
  // Your code
} catch (e) {
  // Show error dialog
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Error'),
      content: Text(e.toString()),
    ),
  );
}
```

## 📱 Navigation

### Navigate to Screen
```dart
Navigator.pushNamed(context, '/dashboard');
```

### Navigate with Arguments
```dart
Navigator.pushNamed(
  context,
  '/quiz-generator',
  arguments: 'Mathematics',
);
```

### Replace Current Screen
```dart
Navigator.pushReplacementNamed(context, '/login');
```

## 🎨 Custom Widgets

### CustomButton
```dart
CustomButton(
  text: 'Login',
  onPressed: () => _handleLogin(),
  isLoading: _isLoading,
  icon: Icons.login,
)
```

### CustomTextField
```dart
CustomTextField(
  label: 'Email',
  controller: _emailController,
  validator: Validators.validateEmail,
  prefixIcon: Icons.email,
)
```

### CategoryCard
```dart
CategoryCard(
  name: 'Mathematics',
  icon: Icons.calculate,
  color: Colors.green,
  progress: 0.75,
  availableQuizzes: 10,
  onTap: () => _navigateToGenerator(),
)
```

## 🧪 Testing Commands

```bash
# Run all tests
flutter test

# Run specific test file
flutter test test/widget_test.dart

# Run with coverage
flutter test --coverage

# Integration tests
flutter drive --target=test_driver/app.dart
```

## 📦 Build Commands

```bash
# Android APK (debug)
flutter build apk --debug

# Android APK (release)
flutter build apk --release

# Android App Bundle
flutter build appbundle --release

# iOS (release)
flutter build ios --release

# Web
flutter build web
```

## 🔍 Debugging

```bash
# Run with verbose logging
flutter run -v

# Check doctor
flutter doctor -v

# Clear build cache
flutter clean

# Analyze code
flutter analyze

# Format code
flutter format .
```

## 🌐 Environment-Specific Config

### Development
```dart
const bool isDevelopment = true;
const String apiUrl = 'https://dev-api.example.com';
```

### Production
```dart
const bool isDevelopment = false;
const String apiUrl = 'https://api.example.com';
```

## 📝 Common Validations

### Email
```dart
Validators.validateEmail(value)
```

### Password (min 6 chars)
```dart
Validators.validatePassword(value)
```

### Name (min 2 chars)
```dart
Validators.validateName(value)
```

### Confirm Password
```dart
Validators.validateConfirmPassword(value, passwordValue)
```

## 🎨 Theme Toggle

### In UI
```dart
IconButton(
  icon: Icon(isDarkMode ? Icons.light_mode : Icons.dark_mode),
  onPressed: () {
    ref.read(themeProvider.notifier).toggleTheme();
  },
)
```

## 📊 Analytics Events (Future Enhancement)

```dart
// Log quiz completion
analytics.logEvent(
  name: 'quiz_completed',
  parameters: {
    'category': quiz.category,
    'score': quiz.score,
  },
);
```

## 🔒 Security Best Practices

1. ✅ Never commit API keys
2. ✅ Use Firestore security rules
3. ✅ Validate user input
4. ✅ Use HTTPS for all requests
5. ✅ Implement rate limiting
6. ✅ Sanitize user-generated content

## 📞 Getting Help

| Issue | Resource |
|-------|----------|
| Flutter Errors | [Flutter Docs](https://docs.flutter.dev) |
| Firebase Issues | [FlutterFire Docs](https://firebase.flutter.dev) |
| Gemini API | [Gemini API Docs](https://ai.google.dev/docs) |
| General Questions | README.md, SETUP_GUIDE.md |

## 🎯 Performance Tips

1. Use `const` constructors where possible
2. Implement lazy loading for lists
3. Cache API responses
4. Optimize images and assets
5. Use `ListView.builder` for long lists
6. Profile with DevTools

## 🐛 Common Issues

| Problem | Solution |
|---------|----------|
| Build fails | Run `flutter clean && flutter pub get` |
| Firebase error | Check `google-services.json` location |
| API key error | Verify key in `app_constants.dart` |
| Widget overflow | Wrap in `SingleChildScrollView` |
| State not updating | Check provider usage |

## 📚 Additional Documentation

- [README.md](README.md) - Full project documentation
- [SETUP_GUIDE.md](SETUP_GUIDE.md) - Detailed setup instructions
- [FIREBASE_SETUP.md](FIREBASE_SETUP.md) - Firebase configuration
- [GEMINI_API_GUIDE.md](GEMINI_API_GUIDE.md) - API integration guide

## 💡 Pro Tips

1. **Hot Reload**: Press `r` in terminal while app is running
2. **Hot Restart**: Press `R` for full restart
3. **DevTools**: Run `flutter pub global activate devtools` then `devtools`
4. **Widget Inspector**: Use Flutter DevTools widget inspector
5. **Performance**: Use `const` keyword extensively

---

**Last Updated**: 2024
**Version**: 1.0.0
