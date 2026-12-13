// Firebase settings for BaonBreak.
//
// Firebase project: BaonBreak (baonbreak).
// To switch projects, edit these values (see FIREBASE_SETUP.md) or run
// `flutterfire configure`.
// These values identify your project; they are not passwords. Access to data
// is protected by the rules in database.rules.json.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;

class DefaultFirebaseOptions {
  /// False until real values replace the placeholders below.
  static bool get isConfigured => !currentPlatform.apiKey.startsWith('TODO');

  static FirebaseOptions get currentPlatform {
    if (kIsWeb) return web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      // Windows desktop and other platforms use the web app's settings.
      _ => web,
    };
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDx81Ad9MK268tYtN57OMrj4lbUSp-vehc',
    appId: '1:851306842641:web:524c65c474a260f80bffb0',
    messagingSenderId: '851306842641',
    projectId: 'baonbreak',
    databaseURL:
        'https://baonbreak-default-rtdb.asia-southeast1.firebasedatabase.app',
    authDomain: 'baonbreak.firebaseapp.com',
    storageBucket: 'baonbreak.firebasestorage.app',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC2PwEY2gID3bsxENfPSalc3wQ8P5l5jC8',
    appId: '1:851306842641:android:f6aaf3928b5590be0bffb0',
    messagingSenderId: '851306842641',
    projectId: 'baonbreak',
    databaseURL:
        'https://baonbreak-default-rtdb.asia-southeast1.firebasedatabase.app',
    storageBucket: 'baonbreak.firebasestorage.app',
  );
}
