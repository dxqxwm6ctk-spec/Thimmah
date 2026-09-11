import 'package:firebase_core/firebase_core.dart';

/// Replaced by `flutterfire configure --out=lib/core/firebase/generated_firebase_options.dart`.
/// Throwing here keeps the local MVP usable until a real Firebase project is selected.
class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw StateError('Firebase is not configured');
}