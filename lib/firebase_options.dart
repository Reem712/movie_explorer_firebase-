import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform.',
        );
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: '//',
    appId: '1:943653186287:web:fd3cc8e207f1c5a6d6091a',
    messagingSenderId: '943653186287',
    projectId: 'movie-app-9f834',
    authDomain: 'movie-app-9f834.firebaseapp.com',
    storageBucket: 'movie-app-9f834.firebasestorage.app',
    measurementId: 'G-VE22L2FT3Y',
  );

  static const FirebaseOptions android = FirebaseOptions(
      apiKey: 'AIzaSyA9IXflQBtrtPncglwSzCbU9luod8YfIrs',
      appId: '1:943653186287:android:438fe5c0a2726eaed6091a',
      messagingSenderId: '943653186287',
      projectId: 'movie-app-9f834',
      storageBucket: 'movie-app-9f834.firebasestorage.app');

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'YOUR_IOS_API_KEY',
    appId: 'YOUR_IOS_APP_ID',
    messagingSenderId: 'YOUR_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT_ID.appspot.com',
    iosBundleId: 'com.example.movieExplorer',
  );
}
