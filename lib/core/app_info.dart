/// معلومات التطبيق الثابتة — مصدر واحد لاسم المطوّر ورقم النسخة، حتى
/// ما ينسخوا حرفياً بأكتر من شاشة ويختلفوا مع الوقت.
///
/// مستعملة بشاشة الإعدادات («حول التطبيق») وبشاشة البداية معاً.
library;

/// اسم المطوّر كما يُعرض للمستخدم.
const appDeveloperName = 'Alhasan Farag';

/// رقم النسخة المعروض — لازم يطابق `version:` بـ`pubspec.yaml`.
///
/// مكتوب يدوياً عن قصد بدل قراءته بـ`package_info_plus`: إضافة حزمة
/// كاملة (وقناة منصّة) لعرض سطر واحد نصّي مبالغة، والقيمة بتتغير مرة
/// كل إصدار مع تعديل `pubspec.yaml` نفسه.
const appVersionLabel = '1.0.1';

/// روابط موقع الدعم الثابت (`support-site/`) — نفس القيمة المضبوطة
/// بـ`support-site/site-config.js`. مصدر واحد حتى ما تتفرّق الروابط
/// بين الموقع والتطبيق مع أي تغيير مستقبلي.
const _supportSiteUrl = 'https://thimmah.netlify.app';
const supportHelpUrl = _supportSiteUrl;
const supportPrivacyUrl = '$_supportSiteUrl/privacy';
const supportTermsUrl = '$_supportSiteUrl/terms';
