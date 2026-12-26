import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Simit-chi Firebase yapılandırma değerleri (`projectId: simit-chi`).
/// `android/app/google-services.json` ve `ios/Runner/GoogleService-Info.plist`
/// dosyalarından Firebase CLI ile üretilmiştir.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Web için Firebase yapılandırılmadı.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions bu platformda desteklenmiyor: $defaultTargetPlatform',
        );
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAbF9E-fdCeRWd4U9CqNKZFupz88Pr8Txw',
    appId: '1:692404538532:android:e556e9d3feb5ab5fc9ea31',
    messagingSenderId: '692404538532',
    projectId: 'simit-chi',
    storageBucket: 'simit-chi.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyAjHAe8qM5atiMdBVOItjDtIhBOMbb5uyU',
    appId: '1:692404538532:ios:3cb73c9997786d89c9ea31',
    messagingSenderId: '692404538532',
    projectId: 'simit-chi',
    storageBucket: 'simit-chi.firebasestorage.app',
    iosBundleId: 'com.simitchi.app',
  );
}
