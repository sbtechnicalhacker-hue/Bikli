# Firebase Configuration Guide

This document provides detailed instructions for setting up Firebase for the AI Quiz App.

## Firebase Project Setup

### 1. Create Firebase Project

1. Visit [Firebase Console](https://console.firebase.google.com/)
2. Click **"Add project"**
3. Enter project name: `ai-quiz-app`
4. Click **"Continue"**
5. (Optional) Disable Google Analytics or configure it
6. Click **"Create project"**
7. Wait for project creation to complete
8. Click **"Continue"**

### 2. Register Your App

#### Android App Registration

1. In Firebase Console, click the **Android icon** to add an Android app
2. Enter the following details:
   - **Android package name**: `com.example.ai_quiz_app`
   - **App nickname** (optional): AI Quiz App
   - **Debug signing certificate SHA-1** (optional, for testing)
3. Click **"Register app"**
4. Download `google-services.json`
5. Move the file to your Flutter project's `android/app/` directory

#### iOS App Registration

1. Click the **iOS icon** to add an iOS app
2. Enter the following details:
   - **iOS bundle ID**: `com.example.aiQuizApp`
   - **App nickname** (optional): AI Quiz App
3. Click **"Register app"**
4. Download `GoogleService-Info.plist`
5. Move the file to your Flutter project's `ios/Runner/` directory

## Firebase Authentication Setup

### Enable Email/Password Authentication

1. In Firebase Console, navigate to **Build > Authentication**
2. Click **"Get started"**
3. Go to **"Sign-in method"** tab
4. Click on **"Email/Password"**
5. Toggle **"Enable"** switch
6. Click **"Save"**

### Optional: Enable Additional Sign-in Methods

For future enhancements, you can enable:
- Google Sign-in
- Apple Sign-in
- Facebook Sign-in
- Phone Authentication

## Cloud Firestore Setup

### 1. Create Database

1. In Firebase Console, navigate to **Build > Firestore Database**
2. Click **"Create database"**
3. Choose **"Start in test mode"** for initial setup
4. Select your preferred **Cloud Firestore location**
   - Recommended: Choose location closest to your users
   - Example: `us-central` for North America
5. Click **"Enable"**

### 2. Configure Security Rules

#### During Development (Test Mode)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if request.time < timestamp.date(2024, 12, 31);
    }
  }
}
```

#### For Production (Secure Rules)
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    function isValidUser(data) {
      return data.keys().hasAll(['name', 'email', 'createdAt']) &&
             data.name is string &&
             data.email is string &&
             data.email == request.auth.token.email;
    }
    
    function isValidQuizResult(data) {
      return data.keys().hasAll(['userId', 'category', 'topic', 'difficulty', 
                                 'score', 'totalQuestions', 'percentageScore', 
                                 'timestamp', 'questions']) &&
             data.userId == request.auth.uid &&
             data.score is int &&
             data.totalQuestions is int &&
             data.percentageScore is number;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow create: if isOwner(userId) && isValidUser(request.resource.data);
      allow update: if isOwner(userId);
      allow delete: if false; // Prevent deletion
    }
    
    // Quiz results collection
    match /quiz_results/{resultId} {
      allow create: if isAuthenticated() && 
                       isValidQuizResult(request.resource.data);
      allow read: if isAuthenticated() && 
                     resource.data.userId == request.auth.uid;
      allow update, delete: if isAuthenticated() && 
                               resource.data.userId == request.auth.uid;
    }
    
    // User progress collection
    match /user_progress/{userId} {
      allow read, write: if isOwner(userId);
    }
    
    // Cached quizzes collection
    match /cached_quizzes/{quizId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && 
                      quizId.matches(request.auth.uid + '_.*');
      allow delete: if isAuthenticated() && 
                       quizId.matches(request.auth.uid + '_.*');
    }
  }
}
```

### 3. Create Indexes (Optional, for better performance)

If you encounter query errors, create these indexes:

1. Go to **Firestore Database > Indexes** tab
2. Click **"Create Index"**

#### Index 1: Quiz Results by User and Timestamp
- **Collection ID**: `quiz_results`
- **Fields**:
  - `userId` (Ascending)
  - `timestamp` (Descending)
- **Query scope**: Collection

#### Index 2: Quiz Results by User, Category, and Timestamp
- **Collection ID**: `quiz_results`
- **Fields**:
  - `userId` (Ascending)
  - `category` (Ascending)
  - `timestamp` (Descending)
- **Query scope**: Collection

## Firestore Database Collections Structure

### users/
```json
{
  "userId_123": {
    "name": "John Doe",
    "email": "john@example.com",
    "createdAt": "2024-01-15T10:30:00.000Z",
    "statistics": {
      "totalQuizzes": 15,
      "averageScore": 78.5,
      "bestCategory": "Mathematics",
      "categoryScores": {
        "Mathematics": 85.2,
        "Science": 72.1
      },
      "lastQuizDate": "2024-01-20T14:20:00.000Z"
    }
  }
}
```

### quiz_results/
```json
{
  "resultId_456": {
    "userId": "userId_123",
    "category": "Mathematics",
    "topic": "Algebra",
    "difficulty": "Medium",
    "score": 8,
    "totalQuestions": 10,
    "percentageScore": 80.0,
    "timestamp": "2024-01-20T14:20:00.000Z",
    "questions": [
      {
        "question": "What is 2 + 2?",
        "options": ["3", "4", "5", "6"],
        "correct_answer": "4",
        "user_answer": "4",
        "explanation": "2 + 2 equals 4."
      }
    ]
  }
}
```

### user_progress/
```json
{
  "userId_123": {
    "categories": {
      "Mathematics": 85.2,
      "Science": 72.1,
      "History": 68.5,
      "Geography": 75.0,
      "General Knowledge": 70.3,
      "Custom": 0
    },
    "lastUpdated": "2024-01-20T14:20:00.000Z"
  }
}
```

### cached_quizzes/
```json
{
  "userId_123_quizId_789": {
    "id": "quizId_789",
    "category": "Science",
    "difficulty": "Easy",
    "topic": "Physics",
    "questions": [...],
    "createdAt": "2024-01-20T14:00:00.000Z",
    "current_question_index": 0,
    "score": 0
  }
}
```

## FlutterFire CLI Setup (Automated)

### 1. Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
```

### 2. Login to Firebase

```bash
firebase login
```

### 3. Configure Your Project

```bash
# Navigate to your Flutter project directory
cd /path/to/ai_quiz_app

# Run configuration command
flutterfire configure
```

This will:
1. Detect your Flutter project
2. Show available Firebase projects
3. Let you select or create a project
4. Automatically configure Android, iOS, and Web platforms
5. Generate `lib/firebase_options.dart`

### 4. Update main.dart

The CLI will show you the initialization code. Your `main.dart` should look like:

```dart
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  
  runApp(MyApp());
}
```

## Testing Firebase Connection

### Test Authentication

```dart
// Test sign-up
try {
  final userCredential = await FirebaseAuth.instance
      .createUserWithEmailAndPassword(
    email: "test@example.com",
    password: "Test123!",
  );
  print('User created: ${userCredential.user?.uid}');
} catch (e) {
  print('Sign-up error: $e');
}
```

### Test Firestore Write

```dart
// Test writing to Firestore
try {
  await FirebaseFirestore.instance.collection('test').add({
    'message': 'Hello Firebase!',
    'timestamp': DateTime.now().toIso8601String(),
  });
  print('Document written successfully');
} catch (e) {
  print('Firestore write error: $e');
}
```

### Test Firestore Read

```dart
// Test reading from Firestore
try {
  final snapshot = await FirebaseFirestore.instance
      .collection('test')
      .limit(1)
      .get();
  print('Documents count: ${snapshot.docs.length}');
} catch (e) {
  print('Firestore read error: $e');
}
```

## Common Firebase Errors and Solutions

### Error 1: "Default Firebase app not initialized"

**Solution**: Ensure `Firebase.initializeApp()` is called before any Firebase service is used.

### Error 2: "Permission denied" in Firestore

**Solution**: Check your Firestore security rules. For development, use test mode rules.

### Error 3: "API key not valid"

**Solution**: 
1. Verify `google-services.json` or `GoogleService-Info.plist` is in the correct location
2. Regenerate configuration files from Firebase Console
3. Rebuild the app

### Error 4: "FirebaseException: [permission-denied]"

**Solution**: Update Firestore security rules to allow the operation.

### Error 5: "Email already in use"

**Solution**: Use a different email or implement "sign in" flow instead of "sign up".

## Best Practices

1. **Security Rules**: Always update rules from test mode to production rules before launching
2. **Indexes**: Create composite indexes for complex queries
3. **Data Validation**: Validate data on client and use security rules for server-side validation
4. **Error Handling**: Implement comprehensive error handling for all Firebase operations
5. **Offline Support**: Enable Firestore offline persistence
6. **Cost Management**: Monitor Firebase usage in the console to avoid unexpected charges

## Monitoring and Analytics

### Enable Firebase Analytics (Optional)

1. Go to **Firebase Console > Analytics**
2. Enable Analytics
3. Add the analytics package to your Flutter app:
```bash
flutter pub add firebase_analytics
```

### Monitor App Performance

1. Go to **Firebase Console > Performance**
2. Enable Performance Monitoring
3. Add the package:
```bash
flutter pub add firebase_performance
```

### Track Errors with Crashlytics

1. Go to **Firebase Console > Crashlytics**
2. Enable Crashlytics
3. Add the package:
```bash
flutter pub add firebase_crashlytics
```

## Additional Resources

- [Firebase Documentation](https://firebase.google.com/docs)
- [FlutterFire Documentation](https://firebase.flutter.dev/)
- [Firebase Console](https://console.firebase.google.com/)
- [Firebase Status Dashboard](https://status.firebase.google.com/)

## Support

If you encounter issues with Firebase setup:
1. Check the [Firebase Documentation](https://firebase.google.com/docs)
2. Review [FlutterFire examples](https://github.com/firebase/flutterfire/tree/master/packages)
3. Ask on [Stack Overflow](https://stackoverflow.com/questions/tagged/firebase+flutter)
4. Visit [Firebase Support](https://firebase.google.com/support)
