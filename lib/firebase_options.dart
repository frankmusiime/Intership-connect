// Placeholder. Generate the real file by running:
//   flutterfire configure
// after `dart pub global activate flutterfire_cli`.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    switch (defaultTargetPlatform) {
      case TargetPlatform.android: return android;
      case TargetPlatform.iOS: return ios;
      default:
        throw UnsupportedError('Platform not configured. Run flutterfire configure.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDtPh8_J_tIu32NKNVPTX-wLnM36bWXvJI',
    appId: '1:62501028948:web:7532519aa6c36c8a2499c1',
    messagingSenderId: '62501028948',
    projectId: 'alu-internship-connect',
    authDomain: 'alu-internship-connect.firebaseapp.com',
    storageBucket: 'alu-internship-connect.firebasestorage.app',
    measurementId: 'G-037JPQPD9Q',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyB76Z0akAgx7rOE7276IkbB5bNQEoMpPzc',
    appId: '1:62501028948:android:73d39f39c764fecf2499c1',
    messagingSenderId: '62501028948',
    projectId: 'alu-internship-connect',
    storageBucket: 'alu-internship-connect.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDGjYVAFKrZsNfYTxsz6Ljm1hBIgBVNEr4',
    appId: '1:62501028948:ios:e7c88284a2116d5f2499c1',
    messagingSenderId: '62501028948',
    projectId: 'alu-internship-connect',
    storageBucket: 'alu-internship-connect.firebasestorage.app',
    iosBundleId: 'rw.alu.internshipconnect',
  );
}
