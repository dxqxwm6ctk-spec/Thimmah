import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../errors/sync_failure_reporter.dart';
import '../supabase/supabase_client.dart';

/// يخزّن توكن FCM تبع هالجهاز بجدول `fcm_tokens` — أساس بعث إشعار
/// push حقيقي لاحقاً (Edge Function `shared-debt-notify`).
///
/// **فشل الكتابة هون ما يمنع تسجيل الدخول أبداً**: نفس فلسفة
/// `SupabaseUserProfileRepository.ensure` — المستخدم دخل فعلاً عند
/// Firebase، وتعذّر تسجيل توكن الإشعارات مش سبب كافٍ نمنعه من
/// التطبيق. أسوأ نتيجة هون: ما بوصله push لهالجهاز، لا أكتر.
class FcmTokenRepository {
  FcmTokenRepository([SupabaseClient? client]) : _client = client;
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? supabaseClient;

  Future<void> register({required String uid, required String token}) async {
    if (!isSupabaseReady) return;
    try {
      await _db.from('fcm_tokens').upsert({
        'token': token,
        'user_id': uid,
        'platform': defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      }, onConflict: 'token').timeout(const Duration(seconds: 3));
    } catch (error, stackTrace) {
      reportSyncFailure('FcmTokenRepository.register', error, stackTrace);
    }
  }

  /// يحذف توكن هالجهاز — يُستدعى عند تسجيل الخروج، حتى ما يضل
  /// المستخدم السابق (أو ضيف بلا حساب) يستقبل إشعارات مستخدم تاني
  /// دخل بعده على نفس الجهاز.
  Future<void> unregister(String token) async {
    if (!isSupabaseReady) return;
    try {
      await _db.from('fcm_tokens').delete().eq('token', token).timeout(const Duration(seconds: 3));
    } catch (error, stackTrace) {
      reportSyncFailure('FcmTokenRepository.unregister', error, stackTrace);
    }
  }
}
