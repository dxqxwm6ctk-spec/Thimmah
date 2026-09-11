import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'firebase_options.dart';

class FirebaseBootstrap {
  static Future<bool> initialize() async {
    try {
      final options = FirebaseOptionsProvider.currentPlatform;
      if (options != null) {
        await Firebase.initializeApp(options: options);
      } else if (kIsWeb) {
        return false;
      } else {
        await Firebase.initializeApp();
      }
      return true;
    } on FirebaseException {
      return false;
    } catch (_) {
      return false;
    }
  }
}