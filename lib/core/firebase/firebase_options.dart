import 'package:firebase_core/firebase_core.dart';
import 'generated_firebase_options.dart' as generated;

/// Values are supplied with `--dart-define` or by native Firebase config.
/// No project credentials are stored in the repository.
class FirebaseOptionsProvider {
  static const projectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
  static const apiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('FIREBASE_APP_ID');
  static const messagingSenderId = String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID');
  static const authDomain = String.fromEnvironment('FIREBASE_AUTH_DOMAIN');
  static const storageBucket = String.fromEnvironment('FIREBASE_STORAGE_BUCKET');

  static bool get hasWebConfiguration => projectId.isNotEmpty && apiKey.isNotEmpty && appId.isNotEmpty && messagingSenderId.isNotEmpty;

  static FirebaseOptions? get currentPlatform {
    if (hasWebConfiguration) return web;
    try {
      return generated.DefaultFirebaseOptions.currentPlatform;
    } on StateError {
      return null;
    }
  }

  static FirebaseOptions get web => FirebaseOptions(
        apiKey: apiKey,
        appId: appId,
        messagingSenderId: messagingSenderId,
        projectId: projectId,
        authDomain: authDomain.isEmpty ? null : authDomain,
        storageBucket: storageBucket.isEmpty ? null : storageBucket,
      );
}