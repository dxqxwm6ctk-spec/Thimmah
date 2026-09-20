import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/supabase/supabase_client.dart';

/// ملف المستخدم المخزّن بـSupabase.
///
/// الهوية نفسها عند Firebase — هذا بس سجل مرافق بيخلّي الاسم والبريد
/// متاحين للاستعلامات بلا ما نسأل Firebase مع كل قراءة.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
  });

  final String uid;
  final String displayName;
  final String email;

  Map<String, dynamic> toJson() => {
        'id': uid,
        'display_name': displayName,
        'email': email,
      };
}

class SupabaseUserProfileRepository {
  SupabaseUserProfileRepository([SupabaseClient? client]) : _client = client;

  final SupabaseClient? _client;

  SupabaseClient get _db => _client ?? supabaseClient;

  /// إنشاء أو تحديث الملف.
  ///
  /// `upsert` بمفتاح `id` بتغني عن قراءة-ثم-كتابة، وبتتجنّب سباقاً
  /// لو انفتح التطبيق على جهازين بنفس اللحظة.
  Future<void> upsert({
    required String uid,
    required String displayName,
    required String email,
  }) async {
    await _db.from('profiles').upsert(
          UserProfile(uid: uid, displayName: displayName, email: email).toJson(),
        );
  }

  /// يتأكد إنه في ملف للمستخدم، وبينشئه لو ما كان موجوداً.
  ///
  /// بينستدعى عند كل تسجيل دخول. الفشل هون **ما بيوقف الدخول**:
  /// المستخدم دخل فعلاً عند Firebase، وتعذّر كتابة سجل مرافق ما
  /// بيستاهل نمنعه من التطبيق.
  Future<void> ensure({
    required String uid,
    required String displayName,
    required String email,
  }) async {
    if (!isSupabaseReady) return;
    try {
      await upsert(uid: uid, displayName: displayName, email: email);
    } on PostgrestException catch (error, stackTrace) {
      // غالباً RLS: المزوّد الخارجي مش مربوط باللوحة بعد. شوف
      // supabase/README.md. هاد أول استدعاء سحابي بعد كل تسجيل دخول —
      // فشله هون مؤشر قوي إن كل الكتابات الجاية بعده رح تفشل لنفس
      // السبب، فمهم نسجّله حتى لو ما بيوقف الدخول نفسه.
      reportSyncFailure('SupabaseUserProfileRepository.ensure', error, stackTrace);
    }
  }
}
