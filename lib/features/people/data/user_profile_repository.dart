import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/supabase/supabase_client.dart';

/// اسم bucket صور الحسابات — عام بالقراءة، مقيّد بالكتابة بمالك الصورة.
/// شوف supabase/migrations/021_profile_phone_photo.sql.
const avatarsBucket = 'avatars';

/// ملف المستخدم المخزّن بـSupabase.
///
/// الهوية نفسها عند Firebase — هذا بس سجل مرافق بيخلّي الاسم والبريد
/// ورقم الهاتف وصورة الحساب متاحين للاستعلامات بلا ما نسأل Firebase
/// مع كل قراءة.
class UserProfile {
  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    this.phone = '',
    this.photoPath,
  });

  final String uid;
  final String displayName;
  final String email;
  final String phone;

  /// مسار الصورة داخل [avatarsBucket] — null لو يستعمل صورة جوجل أو
  /// لا صورة إطلاقاً.
  final String? photoPath;

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        uid: json['id'] as String,
        displayName: json['display_name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        phone: json['phone'] as String? ?? '',
        photoPath: json['photo_path'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': uid,
        'display_name': displayName,
        'email': email,
        'phone': phone,
        'photo_path': photoPath,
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
    String phone = '',
    String? photoPath,
  }) async {
    await _db.from('profiles').upsert(
          UserProfile(
            uid: uid,
            displayName: displayName,
            email: email,
            phone: phone,
            photoPath: photoPath,
          ).toJson(),
        );
  }

  /// يتأكد إنه في ملف للمستخدم، وبينشئه لو ما كان موجوداً.
  ///
  /// بينستدعى عند كل تسجيل دخول. الفشل هون **ما بيوقف الدخول**:
  /// المستخدم دخل فعلاً عند Firebase، وتعذّر كتابة سجل مرافق ما
  /// بيستاهل نمنعه من التطبيق.
  ///
  /// ملاحظة: منستعمل `update` مش `upsert` كامل لو الصف موجود أصلاً —
  /// `handle_new_user` (تريغر Supabase) بينشئ الصف عند أول دخول،
  /// وupsert كامل هون كان رح يفرّغ `phone`/`photo_path` بكل تسجيل
  /// دخول جديد لأنه بيرسل القيم الافتراضية الفاضية فوق أي شي حفظه
  /// المستخدم يدوياً بشاشة الملف الشخصي.
  Future<void> ensure({
    required String uid,
    required String displayName,
    required String email,
  }) async {
    if (!isSupabaseReady) return;
    // timeout عمدي — هذا أول استدعاء سحابي بعد تسجيل الدخول. لو علق
    // بلا timeout على أندرويد ببطء الشبكة، التطبيق بيبدو عالقاً،
    // مع أن فشله هنا لا يمنع المستخدم من الدخول — هو فشل بكتابة سجل 
    // مرافق فقط، ليس فشل في هوية Firebase التي تمت فعلاً.
    const timeout = Duration(seconds: 10);
    try {
      final existing = await _db
          .from('profiles')
          .select('id')
          .eq('id', uid)
          .maybeSingle()
          .timeout(timeout);
      if (existing == null) {
        await upsert(uid: uid, displayName: displayName, email: email)
            .timeout(timeout);
      } else {
        await _db
            .from('profiles')
            .update({'display_name': displayName, 'email': email})
            .eq('id', uid)
            .timeout(timeout);
      }
    } on PostgrestException catch (error, stackTrace) {
      // غالباً RLS: المزوّد الخارجي مش مربوط باللوحة بعد. شوف
      // supabase/README.md. هاد أول استدعاء سحابي بعد كل تسجيل دخول —
      // فشله هون مؤشر قوي إن كل الكتابات الجاية بعده رح تفشل لنفس
      // السبب، فمهم نسجّله حتى لو ما بيوقف الدخول نفسه.
      reportSyncFailure('SupabaseUserProfileRepository.ensure', error, stackTrace);
    } on TimeoutException catch (error, stackTrace) {
      reportSyncFailure('SupabaseUserProfileRepository.ensure timeout', error, stackTrace);
    }
  }

  /// جلب ملف المستخدم — null لو ما لقاه أو Supabase غير مهيّأ.
  Future<UserProfile?> fetch(String uid) async {
    if (!isSupabaseReady) return null;
    try {
      final row = await _db.from('profiles').select().eq('id', uid).maybeSingle();
      return row == null ? null : UserProfile.fromJson(row);
    } on PostgrestException catch (error, stackTrace) {
      reportSyncFailure('SupabaseUserProfileRepository.fetch', error, stackTrace);
      return null;
    }
  }

  /// تحديث الاسم ورقم الهاتف من شاشة الملف الشخصي.
  Future<void> updateDetails({
    required String uid,
    required String displayName,
    required String phone,
  }) async {
    await _db
        .from('profiles')
        .update({'display_name': displayName, 'phone': phone})
        .eq('id', uid);
  }

  /// رفع صورة حساب جديدة وربطها بالملف. المسار يبلّش بـuid المستخدم
  /// (`$uid/...`) لأن سياسة الكتابة على bucket avatars بتفحص هذا
  /// الجزء مباشرة — شوف الميغريشن 021.
  ///
  /// بيرجّع رابط عام دائم (bucket عام) بلا حاجة لتجديد، عكس نمط
  /// space-files الخاص.
  Future<String> uploadAvatar(String uid, File file) async {
    final extension = file.path.contains('.') ? file.path.split('.').last.toLowerCase() : 'jpg';
    final path = '$uid/${DateTime.now().millisecondsSinceEpoch}-${Random.secure().nextInt(1 << 32)}.$extension';
    try {
      await _db.storage.from(avatarsBucket).upload(
            path,
            file,
            fileOptions: const FileOptions(upsert: true),
          );
      final oldPath = (await fetch(uid))?.photoPath;
      await _db.from('profiles').update({'photo_path': path}).eq('id', uid);
      if (oldPath != null && oldPath != path) {
        // تنظيف الصورة القديمة — فشلها ما بيستاهل يفشّل رفع الصورة
        // الجديدة، فالمستخدم شاف نتيجة رفعه فعلاً.
        _db.storage.from(avatarsBucket).remove([oldPath]).ignore();
      }
      return _db.storage.from(avatarsBucket).getPublicUrl(path);
    } catch (error, stackTrace) {
      reportSyncFailure('SupabaseUserProfileRepository.uploadAvatar', error, stackTrace);
      rethrow;
    }
  }

  String publicAvatarUrl(String path) => _db.storage.from(avatarsBucket).getPublicUrl(path);
}
