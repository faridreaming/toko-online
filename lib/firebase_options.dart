import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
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
        throw UnsupportedError('iOS belum dikonfigurasi.');
      case TargetPlatform.macOS:
        throw UnsupportedError('macOS belum dikonfigurasi.');
      case TargetPlatform.windows:
        throw UnsupportedError('Windows belum dikonfigurasi.');
      case TargetPlatform.linux:
        throw UnsupportedError('Linux belum dikonfigurasi.');
      default:
        throw UnsupportedError('Platform tidak didukung.');
    }
  }

  // TODO: Ganti apiKey dan appId di bawah dengan nilai dari Firebase Console
  // Firebase Console → Project Settings → General → Your apps → Web app
  // Jika belum ada web app, klik "Add app" → pilih Web (</>)
  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDuRDlL6ye8QcNydcQPUHWz24Wpbdab3ZI',
    appId: '1:187353831847:web:GANTI_DENGAN_WEB_APP_ID',
    messagingSenderId: '187353831847',
    projectId: 'toko-online-611d2',
    storageBucket: 'toko-online-611d2.firebasestorage.app',
    // authDomain: 'toko-online-611d2.firebaseapp.com',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyDuRDlL6ye8QcNydcQPUHWz24Wpbdab3ZI',
    appId: '1:187353831847:android:b845910afb7210dc2b7e82',
    messagingSenderId: '187353831847',
    projectId: 'toko-online-611d2',
    storageBucket: 'toko-online-611d2.firebasestorage.app',
  );
}
