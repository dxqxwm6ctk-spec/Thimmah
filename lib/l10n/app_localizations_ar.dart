// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'ذمّتي';

  @override
  String get greeting => 'مرحباً 👋';

  @override
  String get homeSubtitle => 'ذمّتي';

  @override
  String get netBalance => 'صافي الرصيد';

  @override
  String get netPosition => 'صافي المركز المالي';

  @override
  String get netPositionHint => 'نقدك + مستحقاتك − التزاماتك';

  @override
  String get cashBalance => 'النقد';

  @override
  String get receivables => 'مستحق لي';

  @override
  String get liabilities => 'مستحق عليّ';

  @override
  String get owedToMe => 'إلي عند الناس';

  @override
  String get owedByMe => 'عليّ للناس';

  @override
  String get recentTransactions => 'آخر العمليات';

  @override
  String get people => 'الأشخاص';

  @override
  String get peopleSubtitle => 'تابع ذمّتك مع كل شخص';

  @override
  String get searchPeople => 'ابحث عن شخص...';

  @override
  String get all => 'الكل';

  @override
  String get owedToThemFilter => 'إلي عندهم';

  @override
  String get owedByThemFilter => 'عليّ لهم';

  @override
  String get noPeopleFound => 'ما لقينا أشخاص بهالاسم';

  @override
  String get statistics => 'الإحصائيات';

  @override
  String get statisticsSubtitle => 'صورة أوضح عن أموالك';

  @override
  String get settings => 'الإعدادات';

  @override
  String get settingsSubtitle => 'خلّ ذمّتك على طريقتك';

  @override
  String get totalDebt => 'إجمالي الدين';

  @override
  String get totalPaid => 'المدفوع';

  @override
  String get remaining => 'المتبقي';

  @override
  String get totalPeople => 'الأشخاص';

  @override
  String get totalTransactions => 'العمليات';

  @override
  String get settledPeople => 'تمت تسويتهم';

  @override
  String get balanceDistribution => 'توزيع الرصيد';

  @override
  String get addPerson => 'إضافة شخص';

  @override
  String get editPerson => 'تعديل الشخص';

  @override
  String get personName => 'اسم الشخص';

  @override
  String get savePerson => 'حفظ الشخص';

  @override
  String get addDebt => 'إضافة دين';

  @override
  String get registerPayment => 'تسجيل دفعة';

  @override
  String get newDebt => 'دين جديد';

  @override
  String get payment => 'دفعة';

  @override
  String get amount => 'المبلغ';

  @override
  String get note => 'الملاحظة';

  @override
  String get saveTransaction => 'حفظ العملية';

  @override
  String get debtToMe => 'إلي عنده';

  @override
  String get debtFromMe => 'عليّ إله';

  @override
  String get settled => 'تمت التسوية';

  @override
  String get transactionHistory => 'سجل العمليات';

  @override
  String get deletePersonTitle => 'حذف الشخص؟';

  @override
  String deletePersonMessage(Object name) {
    return 'سيتم حذف $name وكل عملياته.';
  }

  @override
  String get cancel => 'إلغاء';

  @override
  String get delete => 'حذف';

  @override
  String get paymentSettled => 'تم تسديد الدين بالكامل 🎉';

  @override
  String get okay => 'حسناً';

  @override
  String get emptyDebts => 'لسه ما عندك أي ديون';

  @override
  String get emptyDebtsHint => 'أضف أول دين حتى تبدأ بمتابعة ذمّتك.';

  @override
  String get emptyTransactions => 'لا توجد عمليات بعد';

  @override
  String get loadingError => 'تعذر تحميل البيانات';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get invalidName => 'اكتب اسم الشخص';

  @override
  String get duplicateName => 'هذا الشخص موجود مسبقاً';

  @override
  String get invalidAmount => 'اكتب مبلغاً أكبر من صفر';

  @override
  String get amountExceedsRemaining => 'المبلغ أكبر من المتبقي';

  @override
  String get missingPerson => 'الشخص غير موجود';

  @override
  String get darkMode => 'الوضع الداكن';

  @override
  String get themeSystem => 'حسب النظام';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String get privacy => 'الخصوصية';

  @override
  String get hideAmounts => 'إخفاء المبالغ';

  @override
  String get language => 'اللغة';

  @override
  String get arabic => 'العربية';

  @override
  String get english => 'English';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get backup => 'النسخ الاحتياطي';

  @override
  String get cloudComingSoon => 'سيضاف مع الحساب السحابي';

  @override
  String get dueDate => 'موعد التسديد';

  @override
  String get reminder => 'التذكير';

  @override
  String get enableReminder => 'تفعيل التذكير';

  @override
  String get chooseDate => 'اختيار التاريخ';

  @override
  String get chooseTime => 'اختيار الوقت';

  @override
  String get clearDate => 'مسح الموعد';

  @override
  String get dueDateSaved => 'تم حفظ موعد التسديد';

  @override
  String get backupExported => 'تم تصدير النسخة الاحتياطية';

  @override
  String get backupRestored => 'تم استرجاع النسخة الاحتياطية';

  @override
  String get backupReplaceWarning => 'سيتم استبدال البيانات الحالية.';
}
