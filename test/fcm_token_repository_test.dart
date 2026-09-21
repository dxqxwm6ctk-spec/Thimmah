import 'package:flutter_test/flutter_test.dart';

import 'package:thimmah/core/notifications/fcm_token_repository.dart';

void main() {
  group('FcmTokenRepository', () {
    test('constructing it does not touch Supabase.instance (lazy — safe before initialization)', () {
      expect(() => FcmTokenRepository(), returnsNormally);
    });

    test('register() does nothing and never throws when Supabase is not ready', () async {
      final repository = FcmTokenRepository();
      await expectLater(repository.register(uid: 'u1', token: 'fake-token'), completes);
    });

    test('unregister() does nothing and never throws when Supabase is not ready', () async {
      final repository = FcmTokenRepository();
      await expectLater(repository.unregister('fake-token'), completes);
    });
  });
}
