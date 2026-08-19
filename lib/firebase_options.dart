import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return web;
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        throw UnsupportedError('macOS not supported');
      case TargetPlatform.windows:
        throw UnsupportedError('Windows not supported');
      case TargetPlatform.linux:
        throw UnsupportedError('Linux not supported');
      default:
        throw UnsupportedError('Platform not supported');
    }
  }

  // TODO: REPLACE THESE VALUES WITH YOURS FROM FIREBASE CONSOLE
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyCjbiRFB7b7g80x_H9inSQp1AhaSzXN1b0', // ← Get from Firebase Console → Web app
    appId: '1:558166710897:web:74b0ad376dcf72f45dd9d0', // ← Get from Firebase Console → Web app
    messagingSenderId: '558166710897', // ← Get from Firebase Console
    projectId: 'dinar-1e342',
    authDomain: 'dinar-1e342.firebaseapp.com',
    storageBucket: 'dinar-1e342.appspot.com',
    measurementId: 'G-FB8RXQ0B8W', // ← Get from Firebase Console → Web app
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCDtCaYHTi1bMosXwRCje-IzBKxG7jFfv4', // ← Get from Firebase Console → Android app
    appId: '1:558166710897:android:bc4a37c4c2b92caa5dd9d0', // ← Get from Firebase Console → Android app
    messagingSenderId: '558166710897', // ← Get from Firebase Console
    projectId: 'dinar-1e342',
    storageBucket: 'dinar-1e342.appspot.com',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCDtCaYHTi1bMosXwRCje-IzBKxG7jFfv4', // ← Get from Firebase Console → iOS app
    appId: '1:558166710897:ios:40090e9bd50620cd5dd9d0', // ← Get from Firebase Console → iOS app
    messagingSenderId: '558166710897', // ← Get from Firebase Console
    projectId: 'dinar-1e342',
    storageBucket: 'dinar-1e342.appspot.com',
    iosBundleId: 'com.example.learningManagementSystem',
  );
}