import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ar, this message translates to:
  /// **'ذمّتي'**
  String get appTitle;

  /// No description provided for @greeting.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً 👋'**
  String get greeting;

  /// No description provided for @homeSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'ذمّتي'**
  String get homeSubtitle;

  /// No description provided for @netBalance.
  ///
  /// In ar, this message translates to:
  /// **'صافي الرصيد'**
  String get netBalance;

  /// No description provided for @netPosition.
  ///
  /// In ar, this message translates to:
  /// **'صافي المركز المالي'**
  String get netPosition;

  /// No description provided for @netPositionHint.
  ///
  /// In ar, this message translates to:
  /// **'نقدك + مستحقاتك − التزاماتك'**
  String get netPositionHint;

  /// No description provided for @cashBalance.
  ///
  /// In ar, this message translates to:
  /// **'النقد'**
  String get cashBalance;

  /// No description provided for @receivables.
  ///
  /// In ar, this message translates to:
  /// **'مستحق لي'**
  String get receivables;

  /// No description provided for @liabilities.
  ///
  /// In ar, this message translates to:
  /// **'مستحق عليّ'**
  String get liabilities;

  /// No description provided for @owedToMe.
  ///
  /// In ar, this message translates to:
  /// **'إلي عند الناس'**
  String get owedToMe;

  /// No description provided for @owedByMe.
  ///
  /// In ar, this message translates to:
  /// **'عليّ للناس'**
  String get owedByMe;

  /// No description provided for @recentTransactions.
  ///
  /// In ar, this message translates to:
  /// **'آخر العمليات'**
  String get recentTransactions;

  /// No description provided for @people.
  ///
  /// In ar, this message translates to:
  /// **'الأشخاص'**
  String get people;

  /// No description provided for @peopleSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'تابع ذمّتك مع كل شخص'**
  String get peopleSubtitle;

  /// No description provided for @searchPeople.
  ///
  /// In ar, this message translates to:
  /// **'ابحث عن شخص...'**
  String get searchPeople;

  /// No description provided for @all.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get all;

  /// No description provided for @owedToThemFilter.
  ///
  /// In ar, this message translates to:
  /// **'إلي عندهم'**
  String get owedToThemFilter;

  /// No description provided for @owedByThemFilter.
  ///
  /// In ar, this message translates to:
  /// **'عليّ لهم'**
  String get owedByThemFilter;

  /// No description provided for @noPeopleFound.
  ///
  /// In ar, this message translates to:
  /// **'ما لقينا أشخاص بهالاسم'**
  String get noPeopleFound;

  /// No description provided for @statistics.
  ///
  /// In ar, this message translates to:
  /// **'الإحصائيات'**
  String get statistics;

  /// No description provided for @statisticsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'صورة أوضح عن أموالك'**
  String get statisticsSubtitle;

  /// No description provided for @settings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get settings;

  /// No description provided for @settingsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'خلّ ذمّتك على طريقتك'**
  String get settingsSubtitle;

  /// No description provided for @totalDebt.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الدين'**
  String get totalDebt;

  /// No description provided for @totalPaid.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get totalPaid;

  /// No description provided for @remaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي'**
  String get remaining;

  /// No description provided for @totalPeople.
  ///
  /// In ar, this message translates to:
  /// **'الأشخاص'**
  String get totalPeople;

  /// No description provided for @totalTransactions.
  ///
  /// In ar, this message translates to:
  /// **'العمليات'**
  String get totalTransactions;

  /// No description provided for @settledPeople.
  ///
  /// In ar, this message translates to:
  /// **'تمت تسويتهم'**
  String get settledPeople;

  /// No description provided for @balanceDistribution.
  ///
  /// In ar, this message translates to:
  /// **'توزيع الرصيد'**
  String get balanceDistribution;

  /// No description provided for @addPerson.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شخص'**
  String get addPerson;

  /// No description provided for @editPerson.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الشخص'**
  String get editPerson;

  /// No description provided for @personName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الشخص'**
  String get personName;

  /// No description provided for @savePerson.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الشخص'**
  String get savePerson;

  /// No description provided for @addDebt.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دين'**
  String get addDebt;

  /// No description provided for @registerPayment.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة'**
  String get registerPayment;

  /// No description provided for @newDebt.
  ///
  /// In ar, this message translates to:
  /// **'دين جديد'**
  String get newDebt;

  /// No description provided for @payment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة'**
  String get payment;

  /// No description provided for @amount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get amount;

  /// No description provided for @note.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة'**
  String get note;

  /// No description provided for @saveTransaction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ العملية'**
  String get saveTransaction;

  /// No description provided for @debtToMe.
  ///
  /// In ar, this message translates to:
  /// **'إلي عنده'**
  String get debtToMe;

  /// No description provided for @debtFromMe.
  ///
  /// In ar, this message translates to:
  /// **'عليّ إله'**
  String get debtFromMe;

  /// No description provided for @settled.
  ///
  /// In ar, this message translates to:
  /// **'تمت التسوية'**
  String get settled;

  /// No description provided for @transactionHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل العمليات'**
  String get transactionHistory;

  /// No description provided for @deletePersonTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الشخص؟'**
  String get deletePersonTitle;

  /// No description provided for @deletePersonMessage.
  ///
  /// In ar, this message translates to:
  /// **'سيتم حذف {name} وكل عملياته.'**
  String deletePersonMessage(Object name);

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @paymentSettled.
  ///
  /// In ar, this message translates to:
  /// **'تم تسديد الدين بالكامل 🎉'**
  String get paymentSettled;

  /// No description provided for @okay.
  ///
  /// In ar, this message translates to:
  /// **'حسناً'**
  String get okay;

  /// No description provided for @emptyDebts.
  ///
  /// In ar, this message translates to:
  /// **'لسه ما عندك أي ديون'**
  String get emptyDebts;

  /// No description provided for @emptyDebtsHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول دين حتى تبدأ بمتابعة ذمّتك.'**
  String get emptyDebtsHint;

  /// No description provided for @emptyTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عمليات بعد'**
  String get emptyTransactions;

  /// No description provided for @loadingError.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل البيانات'**
  String get loadingError;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get retry;

  /// No description provided for @invalidName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم الشخص'**
  String get invalidName;

  /// No description provided for @duplicateName.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشخص موجود مسبقاً'**
  String get duplicateName;

  /// No description provided for @invalidAmount.
  ///
  /// In ar, this message translates to:
  /// **'اكتب مبلغاً أكبر من صفر'**
  String get invalidAmount;

  /// No description provided for @amountExceedsRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ أكبر من المتبقي'**
  String get amountExceedsRemaining;

  /// No description provided for @missingPerson.
  ///
  /// In ar, this message translates to:
  /// **'الشخص غير موجود'**
  String get missingPerson;

  /// No description provided for @darkMode.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الداكن'**
  String get darkMode;

  /// No description provided for @themeSystem.
  ///
  /// In ar, this message translates to:
  /// **'حسب النظام'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ar, this message translates to:
  /// **'فاتح'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ar, this message translates to:
  /// **'داكن'**
  String get themeDark;

  /// No description provided for @privacy.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية'**
  String get privacy;

  /// No description provided for @hideAmounts.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المبالغ'**
  String get hideAmounts;

  /// No description provided for @language.
  ///
  /// In ar, this message translates to:
  /// **'اللغة'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In ar, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In ar, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @profile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profile;

  /// No description provided for @reminders.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get reminders;

  /// No description provided for @backup.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي'**
  String get backup;

  /// No description provided for @cloudComingSoon.
  ///
  /// In ar, this message translates to:
  /// **'سيضاف مع الحساب السحابي'**
  String get cloudComingSoon;

  /// No description provided for @dueDate.
  ///
  /// In ar, this message translates to:
  /// **'موعد التسديد'**
  String get dueDate;

  /// No description provided for @reminder.
  ///
  /// In ar, this message translates to:
  /// **'التذكير'**
  String get reminder;

  /// No description provided for @enableReminder.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل التذكير'**
  String get enableReminder;

  /// No description provided for @chooseDate.
  ///
  /// In ar, this message translates to:
  /// **'اختيار التاريخ'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In ar, this message translates to:
  /// **'اختيار الوقت'**
  String get chooseTime;

  /// No description provided for @clearDate.
  ///
  /// In ar, this message translates to:
  /// **'مسح الموعد'**
  String get clearDate;

  /// No description provided for @dueDateSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ موعد التسديد'**
  String get dueDateSaved;

  /// No description provided for @backupExported.
  ///
  /// In ar, this message translates to:
  /// **'تم تصدير النسخة الاحتياطية'**
  String get backupExported;

  /// No description provided for @backupRestored.
  ///
  /// In ar, this message translates to:
  /// **'تم استرجاع النسخة الاحتياطية'**
  String get backupRestored;

  /// No description provided for @backupReplaceWarning.
  ///
  /// In ar, this message translates to:
  /// **'سيتم استبدال البيانات الحالية.'**
  String get backupReplaceWarning;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
