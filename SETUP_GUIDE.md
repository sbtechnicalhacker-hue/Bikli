# AI Quiz App - Complete Setup Guide

This guide will walk you through setting up the Flutter AI Quiz Application from scratch.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Flutter Environment Setup](#flutter-environment-setup)
3. [Firebase Setup](#firebase-setup)
4. [Google Gemini API Setup](#google-gemini-api-setup)
5. [Project Configuration](#project-configuration)
6. [Running the App](#running-the-app)
7. [Testing](#testing)
8. [Deployment](#deployment)

## Prerequisites

Before you begin, ensure you have the following installed:

- **Operating System**: Windows, macOS, or Linux
- **Flutter SDK**: Version 3.0 or higher
- **Dart SDK**: Version 2.17 or higher
- **IDE**: Android Studio, VS Code, or IntelliJ IDEA
- **Git**: For version control
- **Google Account**: For Firebase and Gemini API

## Flutter Environment Setup

### 1. Install Flutter

**macOS/Linux:**
```bash
# Download Flutter SDK
git clone https://github.com/flutter/flutter.git -b stable

# Add Flutter to PATH
export PATH="$PATH:`pwd`/flutter/bin"

# Run flutter doctor
flutter doctor
```

**Windows:**
1. Download Flutter SDK from [flutter.dev](https://flutter.dev)
2. Extract to desired location
3. Add Flutter bin directory to PATH
4. Run `flutter doctor` in PowerShell/CMD

### 2. Install Required Tools

**Android Development:**
- Install Android Studio
- Install Android SDK (API 21 or higher)
- Set up Android emulator or connect physical device

**iOS Development (macOS only):**
- Install Xcode from Mac App Store
- Install Xcode command-line tools: `xcode-select --install`
- Install CocoaPods: `sudo gem install cocoapods`

### 3. Verify Installation
```bash
flutter doctor -v
```

Ensure all checkmarks are green for your target platform.

## Firebase Setup

### Step 1: Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `ai-quiz-app` (or your preferred name)
4. Disable Google Analytics (optional)
5. Click "Create project"

### Step 2: Enable Authentication

1. In Firebase Console, go to **Build > Authentication**
2. Click "Get started"
3. Enable **Email/Password** authentication
4. Click "Save"

### Step 3: Create Firestore Database

1. Go to **Build > Firestore Database**
2. Click "Create database"
3. Select "Start in test mode" (we'll add security rules later)
4. Choose your preferred region
5. Click "Enable"

### Step 4: Set Firestore Security Rules

1. Go to **Firestore Database > Rules**
2. Replace with the following rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Helper function to check if user is authenticated
    function isAuthenticated() {
      return request.auth != null;
    }
    
    // Helper function to check if user owns the document
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    // Users collection
    match /users/{userId} {
      allow read: if isAuthenticated();
      allow write: if isOwner(userId);
    }
    
    // Quiz results collection
    match /quiz_results/{resultId} {
      allow create: if isAuthenticated();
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
      allow read, write: if isAuthenticated();
    }
  }
}
```

3. Click "Publish"

### Step 5: Register Apps

#### For Android:

1. In Firebase Console, click "Add app" > Android icon
2. Enter Android package name: `com.example.ai_quiz_app`
3. Download `google-services.json`
4. Place file in `android/app/` directory
5. Follow the Firebase setup instructions

#### For iOS:

1. In Firebase Console, click "Add app" > iOS icon
2. Enter iOS bundle ID: `com.example.aiQuizApp`
3. Download `GoogleService-Info.plist`
4. Place file in `ios/Runner/` directory
5. Follow the Firebase setup instructions

### Step 6: FlutterFire CLI Configuration (Recommended)

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Login to Firebase
firebase login

# Configure Firebase for your Flutter project
flutterfire configure
```

This will automatically:
- Create `firebase_options.dart`
- Update platform-specific configuration
- Link your Flutter app to Firebase project

## Google Gemini API Setup

### Step 1: Get API Key

1. Go to [Google AI Studio](https://makersuite.google.com/app/apikey)
2. Sign in with your Google account
3. Click "Create API Key"
4. Choose your Firebase project (or create new project)
5. Copy the generated API key

### Step 2: Configure API Key

**Option 1: Direct Configuration (Not Recommended for Production)**

Edit `lib/constants/app_constants.dart`:
```dart
static const String geminiApiKey = 'YOUR_ACTUAL_API_KEY_HERE';
```

**Option 2: Environment Variables (Recommended)**

1. Create `.env` file in project root:
```
GEMINI_API_KEY=your_actual_api_key_here
```

2. Add to `.gitignore`:
```
.env
```

3. Install flutter_dotenv:
```bash
flutter pub add flutter_dotenv
```

4. Update `pubspec.yaml`:
```yaml
flutter:
  assets:
    - .env
```

5. Load in `main.dart`:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

void main() async {
  await dotenv.load();
  // ... rest of initialization
}
```

6. Use in code:
```dart
import 'package:flutter_dotenv/flutter_dotenv.dart';

final apiKey = dotenv.env['GEMINI_API_KEY'] ?? '';
```

## Project Configuration

### 1. Clone/Download Project
```bash
git clone <repository-url>
cd ai_quiz_app
```

### 2. Install Dependencies
```bash
flutter pub get
```

### 3. Update Android Configuration

**android/app/build.gradle:**
```gradle
android {
    compileSdkVersion 33
    
    defaultConfig {
        applicationId "com.example.ai_quiz_app"
        minSdkVersion 21  // Required for Firebase
        targetSdkVersion 33
        versionCode 1
        versionName "1.0.0"
        multiDexEnabled true
    }
}

dependencies {
    implementation 'com.android.support:multidex:1.0.3'
}
```

**android/build.gradle:**
```gradle
buildscript {
    dependencies {
        classpath 'com.google.gms:google-services:4.3.15'
    }
}
```

**android/app/build.gradle (bottom):**
```gradle
apply plugin: 'com.google.gms.google-services'
```

### 4. Update iOS Configuration

**ios/Podfile:**
```ruby
platform :ios, '12.0'

# Uncomment this line
use_frameworks!

post_install do |installer|
  installer.pods_project.targets.each do |target|
    flutter_additional_ios_build_settings(target)
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '12.0'
    end
  end
end
```

**Install Pods:**
```bash
cd ios
pod install
cd ..
```

### 5. Verify Firebase Configuration

**Check files exist:**
- `android/app/google-services.json`
- `ios/Runner/GoogleService-Info.plist`
- `lib/firebase_options.dart`

## Running the App

### 1. Start an Emulator/Simulator

**Android:**
```bash
# List available emulators
flutter emulators

# Launch emulator
flutter emulators --launch <emulator_id>
```

**iOS:**
```bash
open -a Simulator
```

### 2. Run the App

```bash
# Run in debug mode
flutter run

# Run on specific device
flutter run -d <device_id>

# List connected devices
flutter devices
```

### 3. Hot Reload

While app is running:
- Press `r` for hot reload
- Press `R` for hot restart
- Press `q` to quit

## Testing

### 1. Test User Accounts

Create test users in Firebase Console:
- Email: `test@example.com`
- Password: `Test123!`

### 2. Test Quiz Generation

1. Login with test account
2. Select a category
3. Click "Generate Quiz"
4. Wait for AI to generate questions
5. Take the quiz
6. View results

### 3. Test Features

- [ ] User registration
- [ ] User login
- [ ] Quiz generation with different categories
- [ ] Quiz play with timer
- [ ] Answer submission
- [ ] Results display
- [ ] Profile statistics
- [ ] Theme toggle
- [ ] Share functionality

## Deployment

### Android Release Build

1. Generate keystore:
```bash
keytool -genkey -v -keystore ~/key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias key
```

2. Create `android/key.properties`:
```properties
storePassword=<password>
keyPassword=<password>
keyAlias=key
storeFile=<path-to-key.jks>
```

3. Update `android/app/build.gradle`:
```gradle
def keystoreProperties = new Properties()
def keystorePropertiesFile = rootProject.file('key.properties')
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(new FileInputStream(keystorePropertiesFile))
}

android {
    signingConfigs {
        release {
            keyAlias keystoreProperties['keyAlias']
            keyPassword keystoreProperties['keyPassword']
            storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
            storePassword keystoreProperties['storePassword']
        }
    }
    buildTypes {
        release {
            signingConfig signingConfigs.release
        }
    }
}
```

4. Build release APK:
```bash
flutter build apk --release
```

5. Build App Bundle:
```bash
flutter build appbundle --release
```

### iOS Release Build

1. Open Xcode:
```bash
open ios/Runner.xcworkspace
```

2. Configure signing in Xcode:
   - Select Runner target
   - Go to Signing & Capabilities
   - Select your team
   - Configure bundle identifier

3. Build archive:
```bash
flutter build ipa
```

4. Upload to App Store Connect using Xcode

## Troubleshooting

### Common Issues

**1. Firebase Connection Error**
- Verify configuration files are in correct locations
- Run `flutterfire configure` again
- Check internet connection

**2. Gemini API Error**
- Verify API key is correct
- Check API quota in Google Cloud Console
- Ensure billing is enabled (if required)

**3. Build Errors**
```bash
flutter clean
flutter pub get
cd ios && pod install && cd ..
flutter run
```

**4. Gradle Issues (Android)**
- Update Gradle version
- Clear Gradle cache: `./gradlew clean`
- Invalidate caches in Android Studio

**5. CocoaPods Issues (iOS)**
```bash
cd ios
pod deintegrate
pod install
cd ..
```

## Support

If you encounter issues:
1. Check the [README.md](README.md) for basic information
2. Review this setup guide
3. Check Flutter documentation: [flutter.dev](https://flutter.dev)
4. Check Firebase documentation: [firebase.google.com](https://firebase.google.com)
5. Create an issue on GitHub

## Next Steps

After successful setup:
1. Customize app branding in `app_constants.dart`
2. Update theme colors in `main.dart`
3. Add more quiz categories
4. Implement additional features
5. Deploy to app stores

Congratulations! Your AI Quiz App should now be up and running! 🎉
