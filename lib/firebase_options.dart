// Generated from android/app/google-services.json for the registered Android app.
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Firebase is not configured for Flutter Web. Run FlutterFire CLI for that platform.',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
      case TargetPlatform.fuchsia:
        throw UnsupportedError(
          'Firebase is not configured for this platform. Run FlutterFire CLI for that platform.',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAegusCncv_xLcC9hp3JYWKY2iEEcm9zeM',
    appId: '1:683880954588:android:2ed0938343676dbf181219',
    messagingSenderId: '683880954588',
    projectId: 'jurika-32cb3',
    storageBucket: 'jurika-32cb3.firebasestorage.app',
  );
}