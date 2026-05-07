/// # Firebase Configuration File
/// 
/// This file contains the Firebase configuration options for different platforms.
/// It stores API keys and project IDs needed to connect the app to Firebase services.
/// 
/// **Firebase Services Used:**
/// - Firestore Database: Stores all user data (transactions, goals, budgets)
/// - Firebase Authentication: Handles user login/registration
/// - Realtime sync: All data updates sync automatically across devices
/// 
/// **Generated from Firebase Console:** spendsnap-24ea6 project
/// 
/// Note: Currently only Android is configured. iOS/web/macOS configs can be added
/// by regenerating this file from the Firebase Console.

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Contains Firebase configuration options for different platforms.
/// Provides the correct Firebase credentials based on the running platform.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'DefaultFirebaseOptions have not been configured for web.',
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          'DefaultFirebaseOptions have not been configured for this platform.',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported on this platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyArXMnIo2xlBpZkc6duLktCvwqxcQq04Pc',
    appId: '1:454345697729:android:a9b53cda2d4daaa54fa740',
    messagingSenderId: '454345697729',
    projectId: 'spendsnap-24ea6',
    storageBucket: 'spendsnap-24ea6.firebasestorage.app',
  );
}