// Placeholder Firebase options. Replace with FlutterFire CLI generated file.
// This stub keeps the project compiling before configuration.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show defaultTargetPlatform, TargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: String.fromEnvironment('FIREBASE_WEB_API_KEY', defaultValue: ''),
        appId: String.fromEnvironment('FIREBASE_WEB_APP_ID', defaultValue: ''),
        messagingSenderId: String.fromEnvironment('FIREBASE_WEB_MESSAGING_SENDER_ID', defaultValue: ''),
        projectId: String.fromEnvironment('FIREBASE_WEB_PROJECT_ID', defaultValue: ''),
        authDomain: String.fromEnvironment('FIREBASE_WEB_AUTH_DOMAIN', defaultValue: ''),
        storageBucket: String.fromEnvironment('FIREBASE_WEB_STORAGE_BUCKET', defaultValue: ''),
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: String.fromEnvironment('FIREBASE_ANDROID_API_KEY', defaultValue: ''),
          appId: String.fromEnvironment('FIREBASE_ANDROID_APP_ID', defaultValue: ''),
          messagingSenderId: String.fromEnvironment('FIREBASE_ANDROID_MESSAGING_SENDER_ID', defaultValue: ''),
          projectId: String.fromEnvironment('FIREBASE_ANDROID_PROJECT_ID', defaultValue: ''),
          storageBucket: String.fromEnvironment('FIREBASE_ANDROID_STORAGE_BUCKET', defaultValue: ''),
        );
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
        return const FirebaseOptions(
          apiKey: String.fromEnvironment('FIREBASE_IOS_API_KEY', defaultValue: ''),
          appId: String.fromEnvironment('FIREBASE_IOS_APP_ID', defaultValue: ''),
          messagingSenderId: String.fromEnvironment('FIREBASE_IOS_MESSAGING_SENDER_ID', defaultValue: ''),
          projectId: String.fromEnvironment('FIREBASE_IOS_PROJECT_ID', defaultValue: ''),
          storageBucket: String.fromEnvironment('FIREBASE_IOS_STORAGE_BUCKET', defaultValue: ''),
          iosBundleId: String.fromEnvironment('FIREBASE_IOS_BUNDLE_ID', defaultValue: ''),
        );
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        // Desktop dev: values optional; Firebase may not initialize on desktop by default.
        return const FirebaseOptions(
          apiKey: '',
          appId: '',
          messagingSenderId: '',
          projectId: '',
        );
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }
}
