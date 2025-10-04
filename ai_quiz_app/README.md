# AI Quiz App

A Flutter educational quiz application using Google Gemini for question generation and Firebase for auth and storage.

## Setup

1. Install Flutter 3.x and Dart.
2. Run `flutterfire configure` to generate `lib/firebase_options.dart` for your Firebase project.
3. Add a `.env` or pass `--dart-define` for `GEMINI_API_KEY` when running:

```
flutter run --dart-define=GEMINI_API_KEY=your_key_here
```

4. Enable Firebase Authentication (email/password) and create Firestore with collections:
   - `users` (document: userID, fields: `name`, `email`, `createdAt`)
   - `quiz_results` (autoID, fields: `userID`, `category`, `score`, `timestamp`, `questions`)
   - `user_progress` (document: userID, fields: categories with progress percentages)

## Features
- Email/Password auth with reset
- Dashboard with categories
- Quiz generation via Gemini, caching, offline-ready
- Quiz play with timer, feedback, sounds, explanations
- Results summary and share
- Profile stats and progress chart
- Material 3, dark/light theme

## Notes
- The included `firebase_options.dart` is a stub; replace it using FlutterFire CLI.
- Ensure Android/iOS platform setup (bundle IDs) and Firebase config files added.
