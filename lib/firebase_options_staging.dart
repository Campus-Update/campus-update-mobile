// Firebase options for the staging app ("Campus Update STG"), registered in
// the same Firebase project as the store app. Written from
// android/app/src/staging/google-services.json and
// ios/config/staging/GoogleService-Info.plist; regenerate if those change.
// ignore_for_file: type=lint
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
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

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDHy05e1pvLKA0Vvz4mw6e8lOxX9ZnOHy8',
    appId: '1:396226749878:android:e8f378f0714b8925abcd17',
    messagingSenderId: '396226749878',
    projectId: 'campus-update-3a2cd',
    storageBucket: 'campus-update-3a2cd.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCAtS2dkHgCxNEr92zRYakNvE-hq23lgfQ',
    appId: '1:396226749878:ios:80cb7d2741abda27abcd17',
    messagingSenderId: '396226749878',
    projectId: 'campus-update-3a2cd',
    storageBucket: 'campus-update-3a2cd.firebasestorage.app',
    iosBundleId: 'com.divacatech.campusUpdate.staging',
  );
}
