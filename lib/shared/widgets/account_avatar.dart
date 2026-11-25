import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_theme.dart';

/// صورة حساب المستخدم — صورة جوجل لو متوفرة، وإلا أول حرف من الاسم
/// أو البريد بدائرة بلون الثيم.
///
/// **Apple ما بتعطي صورة إطلاقاً**: "Sign in with Apple" مصمّمة
/// لتقليل البيانات المشاركة، فما بترجّع `photoURL` أبداً (ولا حتى
/// اسم لو المستخدم اختار إخفاء بريده). لهيك البديل بالأحرف هون مش
/// حالة استثنائية نادرة — هو الحالة الطبيعية لكل مستخدمي Apple،
/// ولازم يبين مقصود لا كأنه صورة ما حمّلت.
class AccountAvatar extends StatelessWidget {
  const AccountAvatar({super.key, required this.photoUrl, required this.fallbackLabel, this.radius = 20});

  /// رابط صورة الحساب (`FirebaseAuth.currentUser?.photoURL`) — null
  /// لمستخدمي Apple أو لحساب بلا صورة.
  final String? photoUrl;

  /// الاسم أو البريد — منستعمل أول حرف منه لما ما يكون في صورة.
  final String fallbackLabel;

  final double radius;

  String get _initial {
    final clean = fallbackLabel.trim();
    if (clean.isEmpty) return '؟';
    return clean.characters.first.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final background = AppTheme.proBgOn(brightness);
    final foreground = AppTheme.brassOn(brightness);

    final initials = CircleAvatar(
      radius: radius,
      backgroundColor: background,
      child: Text(
        _initial,
        style: AppTheme.bodyStyle.copyWith(color: foreground, fontWeight: FontWeight.w700, fontSize: radius * 0.8),
      ),
    );

    final url = photoUrl?.trim() ?? '';
    if (url.isEmpty) return initials;

    return ClipOval(
      child: Image.network(
        url,
        width: radius * 2,
        height: radius * 2,
        fit: BoxFit.cover,
        // فشل التحميل (بلا إنترنت، رابط منتهي) ما لازم يعطي أيقونة
        // خطأ مكسورة — منرجع لنفس بديل الأحرف بهدوء.
        errorBuilder: (context, error, stackTrace) => initials,
        loadingBuilder: (context, child, progress) => progress == null
            ? child
            : SizedBox(
                width: radius * 2,
                height: radius * 2,
                child: ColoredBox(
                  color: background,
                  child: Center(
                    child: SizedBox(
                      width: radius * 0.6,
                      height: radius * 0.6,
                      child: CircularProgressIndicator(strokeWidth: 2, color: foreground),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
