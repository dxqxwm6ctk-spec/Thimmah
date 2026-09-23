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

  /// No description provided for @money.
  ///
  /// In ar, this message translates to:
  /// **'المال'**
  String get money;

  /// No description provided for @moneySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل أموالك في مكان واحد'**
  String get moneySubtitle;

  /// No description provided for @exportTransactions.
  ///
  /// In ar, this message translates to:
  /// **'تصدير العمليات'**
  String get exportTransactions;

  /// No description provided for @exportPdf.
  ///
  /// In ar, this message translates to:
  /// **'تصدير PDF'**
  String get exportPdf;

  /// No description provided for @exportCsv.
  ///
  /// In ar, this message translates to:
  /// **'تصدير CSV'**
  String get exportCsv;

  /// No description provided for @totalBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الكلي'**
  String get totalBalance;

  /// No description provided for @manageDebtsAndPeople.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الديون والأشخاص'**
  String get manageDebtsAndPeople;

  /// No description provided for @categories.
  ///
  /// In ar, this message translates to:
  /// **'التصنيفات'**
  String get categories;

  /// No description provided for @templates.
  ///
  /// In ar, this message translates to:
  /// **'القوالب'**
  String get templates;

  /// No description provided for @recurringTransactions.
  ///
  /// In ar, this message translates to:
  /// **'المتكررة'**
  String get recurringTransactions;

  /// No description provided for @expensesTab.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات'**
  String get expensesTab;

  /// No description provided for @incomeTab.
  ///
  /// In ar, this message translates to:
  /// **'الدخل'**
  String get incomeTab;

  /// No description provided for @accountsTab.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات'**
  String get accountsTab;

  /// No description provided for @addExpense.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مصروف'**
  String get addExpense;

  /// No description provided for @addIncome.
  ///
  /// In ar, this message translates to:
  /// **'إضافة دخل'**
  String get addIncome;

  /// No description provided for @searchByNote.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالملاحظة...'**
  String get searchByNote;

  /// No description provided for @sort.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب'**
  String get sort;

  /// No description provided for @sortNewestFirst.
  ///
  /// In ar, this message translates to:
  /// **'الأحدث أولاً'**
  String get sortNewestFirst;

  /// No description provided for @sortOldestFirst.
  ///
  /// In ar, this message translates to:
  /// **'الأقدم أولاً'**
  String get sortOldestFirst;

  /// No description provided for @sortAmountDesc.
  ///
  /// In ar, this message translates to:
  /// **'الأعلى مبلغاً'**
  String get sortAmountDesc;

  /// No description provided for @sortAmountAsc.
  ///
  /// In ar, this message translates to:
  /// **'الأقل مبلغاً'**
  String get sortAmountAsc;

  /// No description provided for @expenseFallbackLabel.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get expenseFallbackLabel;

  /// No description provided for @incomeFallbackLabel.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get incomeFallbackLabel;

  /// No description provided for @noMatchingTransactions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عمليات مطابقة'**
  String get noMatchingTransactions;

  /// No description provided for @addAccount.
  ///
  /// In ar, this message translates to:
  /// **'أضف حساباً'**
  String get addAccount;

  /// No description provided for @reconcileAccount.
  ///
  /// In ar, this message translates to:
  /// **'تسوية الحساب'**
  String get reconcileAccount;

  /// No description provided for @exportAccountStatement.
  ///
  /// In ar, this message translates to:
  /// **'تصدير كشف الحساب'**
  String get exportAccountStatement;

  /// No description provided for @addFirstAccount.
  ///
  /// In ar, this message translates to:
  /// **'أضف حسابك الأول'**
  String get addFirstAccount;

  /// No description provided for @templateAdded.
  ///
  /// In ar, this message translates to:
  /// **'أُضيفت {name}'**
  String templateAdded(Object name);

  /// No description provided for @reconcileTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسوية {name}'**
  String reconcileTitle(Object name);

  /// No description provided for @recordedBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المسجَّل: {amount}'**
  String recordedBalance(Object amount);

  /// No description provided for @actualBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الفعلي'**
  String get actualBalance;

  /// No description provided for @accountAlreadyBalanced.
  ///
  /// In ar, this message translates to:
  /// **'الحساب متوازن أصلاً — لا حاجة لتسوية.'**
  String get accountAlreadyBalanced;

  /// No description provided for @reconcileIncomePreview.
  ///
  /// In ar, this message translates to:
  /// **'رح تُنشأ عملية دخل تصحيحية بقيمة {amount}'**
  String reconcileIncomePreview(Object amount);

  /// No description provided for @reconcileExpensePreview.
  ///
  /// In ar, this message translates to:
  /// **'رح تُنشأ عملية مصروف تصحيحية بقيمة {amount}'**
  String reconcileExpensePreview(Object amount);

  /// No description provided for @reconcileAction.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get reconcileAction;

  /// No description provided for @enterValidBalance.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رصيداً صالحاً'**
  String get enterValidBalance;

  /// No description provided for @accountName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الحساب'**
  String get accountName;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @noCategory.
  ///
  /// In ar, this message translates to:
  /// **'بلا تصنيف'**
  String get noCategory;

  /// No description provided for @category.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get category;

  /// No description provided for @suggestedCategoryHint.
  ///
  /// In ar, this message translates to:
  /// **'مقترح بناءً على عمليات سابقة بنفس الملاحظة'**
  String get suggestedCategoryHint;

  /// No description provided for @transactionSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ العملية'**
  String get transactionSaveFailed;

  /// No description provided for @registeredAccountFallback.
  ///
  /// In ar, this message translates to:
  /// **'حساب مسجل'**
  String get registeredAccountFallback;

  /// No description provided for @biometricLockOn.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق ببصمة/وجه'**
  String get biometricLockOn;

  /// No description provided for @biometricLockUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق (لا يوجد بصمة مسجَّلة على الجهاز)'**
  String get biometricLockUnavailable;

  /// No description provided for @auditHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجل التدقيق'**
  String get auditHistory;

  /// No description provided for @auditHistorySubtitle.
  ///
  /// In ar, this message translates to:
  /// **'كل تعديل على بياناتك بترتيب زمني'**
  String get auditHistorySubtitle;

  /// No description provided for @registeredAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب المسجّل'**
  String get registeredAccount;

  /// No description provided for @logout.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get logout;

  /// No description provided for @login.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get login;

  /// No description provided for @loginHint.
  ///
  /// In ar, this message translates to:
  /// **'احفظ بياناتك على حسابك'**
  String get loginHint;

  /// No description provided for @deleteAccountPermanently.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب نهائياً'**
  String get deleteAccountPermanently;

  /// No description provided for @deleteAccountHint.
  ///
  /// In ar, this message translates to:
  /// **'يحذف كل بياناتك من التطبيق ويسجّل خروجك'**
  String get deleteAccountHint;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In ar, this message translates to:
  /// **'رح تنحذف كل بياناتك والأشخاص والديون والمعاملات المرتبطة فيها نهائياً، وبعدها رح يتم تسجيل خروجك.\n\nما في طريقة تستعيدهم بعدها. لو بدك تحتفظ بنسخة، أطلع نسخة احتياطية أول من الإعدادات ← النسخ الاحتياطي.'**
  String get deleteAccountWarning;

  /// No description provided for @continueAction.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get continueAction;

  /// No description provided for @finalConfirmationTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد أخير'**
  String get finalConfirmationTitle;

  /// No description provided for @typeDeleteToConfirm.
  ///
  /// In ar, this message translates to:
  /// **'اكتب كلمة «حذف» للتأكيد:'**
  String get typeDeleteToConfirm;

  /// No description provided for @deleteConfirmationWord.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get deleteConfirmationWord;

  /// No description provided for @deleteForever.
  ///
  /// In ar, this message translates to:
  /// **'احذف نهائياً'**
  String get deleteForever;

  /// No description provided for @deletingAccount.
  ///
  /// In ar, this message translates to:
  /// **'جاري حذف الحساب…'**
  String get deletingAccount;

  /// No description provided for @accountDeleted.
  ///
  /// In ar, this message translates to:
  /// **'انحذفت بياناتك وتم تسجيل الخروج'**
  String get accountDeleted;

  /// No description provided for @accountDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الحساب، حاول مرة أخرى'**
  String get accountDeleteFailed;

  /// No description provided for @exportedAtLabel.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ التصدير: {date}'**
  String exportedAtLabel(Object date);

  /// No description provided for @peopleCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'الأشخاص: {count}'**
  String peopleCountLabel(Object count);

  /// No description provided for @debtTransactionsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'معاملات الديون: {count}'**
  String debtTransactionsCountLabel(Object count);

  /// No description provided for @accountsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات: {count}'**
  String accountsCountLabel(Object count);

  /// No description provided for @financeTransactionsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'العمليات المالية: {count}'**
  String financeTransactionsCountLabel(Object count);

  /// No description provided for @plans.
  ///
  /// In ar, this message translates to:
  /// **'الخطط'**
  String get plans;

  /// No description provided for @plansSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'خطط لالتزاماتك وأهدافك'**
  String get plansSubtitle;

  /// No description provided for @financialCalendar.
  ///
  /// In ar, this message translates to:
  /// **'التقويم المالي'**
  String get financialCalendar;

  /// No description provided for @billsTab.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get billsTab;

  /// No description provided for @subscriptionsTab.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات'**
  String get subscriptionsTab;

  /// No description provided for @budgetsTab.
  ///
  /// In ar, this message translates to:
  /// **'الميزانيات'**
  String get budgetsTab;

  /// No description provided for @goalsTab.
  ///
  /// In ar, this message translates to:
  /// **'الأهداف'**
  String get goalsTab;

  /// No description provided for @addBill.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فاتورة'**
  String get addBill;

  /// No description provided for @searchByBillName.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الفاتورة...'**
  String get searchByBillName;

  /// No description provided for @billStatusAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get billStatusAll;

  /// No description provided for @billStatusUnpaid.
  ///
  /// In ar, this message translates to:
  /// **'غير مدفوعة'**
  String get billStatusUnpaid;

  /// No description provided for @billStatusOverdue.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get billStatusOverdue;

  /// No description provided for @billStatusPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get billStatusPaid;

  /// No description provided for @billDueDateLabel.
  ///
  /// In ar, this message translates to:
  /// **'موعد التسديد: {date}'**
  String billDueDateLabel(Object date);

  /// No description provided for @deleteBillTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حذف الفاتورة'**
  String get deleteBillTooltip;

  /// No description provided for @noMatchingBills.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير مطابقة'**
  String get noMatchingBills;

  /// No description provided for @tryChangingSearchOrFilter.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تغيير البحث أو الفلتر.'**
  String get tryChangingSearchOrFilter;

  /// No description provided for @addSubscription.
  ///
  /// In ar, this message translates to:
  /// **'إضافة اشتراك'**
  String get addSubscription;

  /// No description provided for @searchBySubscriptionName.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم الاشتراك...'**
  String get searchBySubscriptionName;

  /// No description provided for @subscriptionStatusAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get subscriptionStatusAll;

  /// No description provided for @subscriptionStatusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشطة'**
  String get subscriptionStatusActive;

  /// No description provided for @subscriptionStatusInactive.
  ///
  /// In ar, this message translates to:
  /// **'موقوفة'**
  String get subscriptionStatusInactive;

  /// No description provided for @nextPaymentLabel.
  ///
  /// In ar, this message translates to:
  /// **'القادم: {date}'**
  String nextPaymentLabel(Object date);

  /// No description provided for @deleteSubscriptionTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حذف الاشتراك'**
  String get deleteSubscriptionTooltip;

  /// No description provided for @noMatchingSubscriptions.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد اشتراكات مطابقة'**
  String get noMatchingSubscriptions;

  /// No description provided for @addBudget.
  ///
  /// In ar, this message translates to:
  /// **'إضافة ميزانية'**
  String get addBudget;

  /// No description provided for @noBudgetsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد ميزانيات بعد'**
  String get noBudgetsYet;

  /// No description provided for @addBudgetHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف ميزانية لتصنيف لمتابعة إنفاقك الشهري عليه.'**
  String get addBudgetHint;

  /// No description provided for @addGoal.
  ///
  /// In ar, this message translates to:
  /// **'إضافة هدف'**
  String get addGoal;

  /// No description provided for @editBudgetTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الميزانية'**
  String get editBudgetTooltip;

  /// No description provided for @deleteBudgetTooltip.
  ///
  /// In ar, this message translates to:
  /// **'حذف الميزانية'**
  String get deleteBudgetTooltip;

  /// No description provided for @spentOfBudget.
  ///
  /// In ar, this message translates to:
  /// **'{spent} من {budget}'**
  String spentOfBudget(Object budget, Object spent);

  /// No description provided for @overBudgetBy.
  ///
  /// In ar, this message translates to:
  /// **'تجاوزت الميزانية بمقدار {amount}'**
  String overBudgetBy(Object amount);

  /// No description provided for @budgetRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي: {amount}'**
  String budgetRemaining(Object amount);

  /// No description provided for @completeGoalAction.
  ///
  /// In ar, this message translates to:
  /// **'إكمال'**
  String get completeGoalAction;

  /// No description provided for @goalRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي: {amount}'**
  String goalRemaining(Object amount);

  /// No description provided for @deleteGoalAction.
  ///
  /// In ar, this message translates to:
  /// **'حذف الهدف'**
  String get deleteGoalAction;

  /// No description provided for @budgetDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الميزانية'**
  String get budgetDeleteFailed;

  /// No description provided for @billDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الفاتورة'**
  String get billDeleteFailed;

  /// No description provided for @subscriptionDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الاشتراك'**
  String get subscriptionDeleteFailed;

  /// No description provided for @goalDeleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حذف الهدف'**
  String get goalDeleteFailed;

  /// No description provided for @goalCompleteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر إكمال الهدف'**
  String get goalCompleteFailed;

  /// No description provided for @addAccountFirst.
  ///
  /// In ar, this message translates to:
  /// **'أضف حساباً أولاً'**
  String get addAccountFirst;

  /// No description provided for @addBillTitle.
  ///
  /// In ar, this message translates to:
  /// **'إضافة فاتورة'**
  String get addBillTitle;

  /// No description provided for @editBillTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الفاتورة'**
  String get editBillTitle;

  /// No description provided for @nameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get nameLabel;

  /// No description provided for @billPaidToggle.
  ///
  /// In ar, this message translates to:
  /// **'تم التسديد'**
  String get billPaidToggle;

  /// No description provided for @enableReminderToggle.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل التذكير'**
  String get enableReminderToggle;

  /// No description provided for @chooseReminderTime.
  ///
  /// In ar, this message translates to:
  /// **'اختيار وقت التذكير'**
  String get chooseReminderTime;

  /// No description provided for @enterAmountGreaterThanZero.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً أكبر من صفر'**
  String get enterAmountGreaterThanZero;

  /// No description provided for @chooseReminderTimeValidation.
  ///
  /// In ar, this message translates to:
  /// **'اختر وقت التذكير'**
  String get chooseReminderTimeValidation;

  /// No description provided for @monthlyAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ الشهري'**
  String get monthlyAmount;

  /// No description provided for @subscriptionSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الاشتراك'**
  String get subscriptionSaveFailed;

  /// No description provided for @targetAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستهدف'**
  String get targetAmount;

  /// No description provided for @goalSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الهدف'**
  String get goalSaveFailed;

  /// No description provided for @categoryLabel.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get categoryLabel;

  /// No description provided for @enterCategoryName.
  ///
  /// In ar, this message translates to:
  /// **'أدخل اسم التصنيف'**
  String get enterCategoryName;

  /// No description provided for @budgetSaveFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر حفظ الميزانية'**
  String get budgetSaveFailed;

  /// No description provided for @editBudgetTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الميزانية'**
  String get editBudgetTitle;

  /// No description provided for @budgetUpdateFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تعديل الميزانية'**
  String get budgetUpdateFailed;

  /// No description provided for @noUpcomingCommitments.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد التزامات مالية قادمة حالياً.'**
  String get noUpcomingCommitments;

  /// No description provided for @overdueBadge.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get overdueBadge;

  /// No description provided for @todayBadge.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get todayBadge;

  /// No description provided for @billLabel.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة'**
  String get billLabel;

  /// No description provided for @subscriptionLabel.
  ///
  /// In ar, this message translates to:
  /// **'اشتراك'**
  String get subscriptionLabel;

  /// No description provided for @debtDueLabel.
  ///
  /// In ar, this message translates to:
  /// **'موعد استحقاق دَين'**
  String get debtDueLabel;

  /// No description provided for @guestReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك محفوظة على هذا الجهاز فقط'**
  String get guestReminderTitle;

  /// No description provided for @guestReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لحفظ معلوماتك وديونك بأمان، والوصول إلها من أي جهاز.'**
  String get guestReminderBody;

  /// No description provided for @guestReminderAction.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get guestReminderAction;

  /// No description provided for @splashTagline.
  ///
  /// In ar, this message translates to:
  /// **'اعرف مين إلك ومين عليك'**
  String get splashTagline;

  /// No description provided for @sectionAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get sectionAccount;

  /// No description provided for @sectionBusiness.
  ///
  /// In ar, this message translates to:
  /// **'المنشأة'**
  String get sectionBusiness;

  /// No description provided for @sectionSecurity.
  ///
  /// In ar, this message translates to:
  /// **'الأمان والخصوصية'**
  String get sectionSecurity;

  /// No description provided for @sectionData.
  ///
  /// In ar, this message translates to:
  /// **'البيانات'**
  String get sectionData;

  /// No description provided for @sectionFeatures.
  ///
  /// In ar, this message translates to:
  /// **'الميزات'**
  String get sectionFeatures;

  /// No description provided for @sectionAppearance.
  ///
  /// In ar, this message translates to:
  /// **'المظهر'**
  String get sectionAppearance;

  /// No description provided for @sectionDangerZone.
  ///
  /// In ar, this message translates to:
  /// **'منطقة الخطر'**
  String get sectionDangerZone;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'قريباً'**
  String get comingSoon;

  /// No description provided for @profileHint.
  ///
  /// In ar, this message translates to:
  /// **'اسمك وصورتك ومعلوماتك'**
  String get profileHint;

  /// No description provided for @remindersHint.
  ///
  /// In ar, this message translates to:
  /// **'مواعيد التنبيه قبل الاستحقاق'**
  String get remindersHint;

  /// No description provided for @hideAmountsHint.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء كل المبالغ فوراً عن أي نظرة عابرة'**
  String get hideAmountsHint;

  /// No description provided for @biometricLockTitle.
  ///
  /// In ar, this message translates to:
  /// **'القفل بالبصمة'**
  String get biometricLockTitle;

  /// No description provided for @backupHint.
  ///
  /// In ar, this message translates to:
  /// **'تصدير نسخة كاملة أو استيرادها'**
  String get backupHint;

  /// No description provided for @guestAccountTitle.
  ///
  /// In ar, this message translates to:
  /// **'تتصفّح كضيف'**
  String get guestAccountTitle;

  /// No description provided for @switchToBusinessTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحويل إلى حساب منشأة'**
  String get switchToBusinessTitle;

  /// No description provided for @switchToIndividualTitle.
  ///
  /// In ar, this message translates to:
  /// **'التحويل إلى حساب فردي'**
  String get switchToIndividualTitle;

  /// No description provided for @switchAccountModeHint.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك بالوضع الآخر تبقى محفوظة — التبديل لا يحذف شيئاً.'**
  String get switchAccountModeHint;

  /// No description provided for @sharedDebtTitle.
  ///
  /// In ar, this message translates to:
  /// **'الذمّة المشتركة'**
  String get sharedDebtTitle;

  /// No description provided for @sharedDebtHint.
  ///
  /// In ar, this message translates to:
  /// **'دَيون مشتركة بينك وبين أشخاص آخرين'**
  String get sharedDebtHint;

  /// No description provided for @storageLocationTitle.
  ///
  /// In ar, this message translates to:
  /// **'مكان حفظ بياناتك'**
  String get storageLocationTitle;

  /// No description provided for @storageLocationHint.
  ///
  /// In ar, this message translates to:
  /// **'اختر إذا بدك بياناتك تتزامن مع حسابك وتظهر على أي جهاز تسجّل دخولك فيه، أو تبقى محلية على هذا الجهاز بس.'**
  String get storageLocationHint;

  /// No description provided for @storageCloudUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة السحابية غير متاحة حالياً على هذا الإصدار.'**
  String get storageCloudUnavailable;

  /// No description provided for @storageSyncTitle.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة مع حسابي'**
  String get storageSyncTitle;

  /// No description provided for @storageSyncHint.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك تُحفظ وتُقرأ من حسابك السحابي — نفسها على أي جهاز.'**
  String get storageSyncHint;

  /// No description provided for @storageLocalTitle.
  ///
  /// In ar, this message translates to:
  /// **'محلي فقط على هذا الجهاز'**
  String get storageLocalTitle;

  /// No description provided for @storageLocalHint.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك تبقى على هذا الجهاز بس، حتى لو حسابك مسجّل دخوله.'**
  String get storageLocalHint;

  /// No description provided for @storageSyncing.
  ///
  /// In ar, this message translates to:
  /// **'جاري المزامنة...'**
  String get storageSyncing;

  /// No description provided for @storageSyncNow.
  ///
  /// In ar, this message translates to:
  /// **'مزامنة الآن'**
  String get storageSyncNow;

  /// No description provided for @storageSyncSuccess.
  ///
  /// In ar, this message translates to:
  /// **'تمت المزامنة بنجاح'**
  String get storageSyncSuccess;

  /// No description provided for @storageSyncFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت المزامنة، حاول مرة أخرى ({error})'**
  String storageSyncFailed(String error);

  /// No description provided for @welcomeFirstRun.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك'**
  String get welcomeFirstRun;

  /// No description provided for @greetingNamed.
  ///
  /// In ar, this message translates to:
  /// **'مرحباً {name} 👋'**
  String greetingNamed(String name);

  /// No description provided for @notificationsTooltip.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notificationsTooltip;

  /// No description provided for @startHere.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ من هنا'**
  String get startHere;

  /// No description provided for @startHereHint.
  ///
  /// In ar, this message translates to:
  /// **'خطوتان، أقل من دقيقة.'**
  String get startHereHint;

  /// No description provided for @addFirstPerson.
  ///
  /// In ar, this message translates to:
  /// **'أضف أول شخص'**
  String get addFirstPerson;

  /// No description provided for @addFirstPersonHint.
  ///
  /// In ar, this message translates to:
  /// **'سجّل سلفة أو ديناً بينك وبين أحدهم.'**
  String get addFirstPersonHint;

  /// No description provided for @addAccountHint.
  ///
  /// In ar, this message translates to:
  /// **'نقداً أو بنكياً، لتتبّع الدخل والمصاريف.'**
  String get addAccountHint;

  /// No description provided for @amountsHiddenHint.
  ///
  /// In ar, this message translates to:
  /// **'المبالغ مخفيّة — اضغط العين لإظهارها.'**
  String get amountsHiddenHint;

  /// No description provided for @netPositionFirstRunHint.
  ///
  /// In ar, this message translates to:
  /// **'سيمتلئ هذا الرقم بمجرد أن تضيف أول شخص أو أول حساب.'**
  String get netPositionFirstRunHint;

  /// No description provided for @auditPersonCreated.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شخص: {name}'**
  String auditPersonCreated(String name);

  /// No description provided for @auditPersonRenamed.
  ///
  /// In ar, this message translates to:
  /// **'تعديل اسم شخص: {from} ← {to}'**
  String auditPersonRenamed(String from, String to);

  /// No description provided for @auditPersonDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حذف شخص: {name}'**
  String auditPersonDeleted(String name);

  /// No description provided for @auditDebtCreated.
  ///
  /// In ar, this message translates to:
  /// **'دَين جديد {direction}: {name}'**
  String auditDebtCreated(String name, String direction);

  /// No description provided for @auditPaymentRecorded.
  ///
  /// In ar, this message translates to:
  /// **'دفعة: {name}'**
  String auditPaymentRecorded(String name);

  /// No description provided for @auditDebtSettled.
  ///
  /// In ar, this message translates to:
  /// **'تسوية كاملة: {name}'**
  String auditDebtSettled(String name);

  /// No description provided for @auditAccountCreated.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حساب: {name}'**
  String auditAccountCreated(String name);

  /// No description provided for @auditTransactionCreated.
  ///
  /// In ar, this message translates to:
  /// **'عملية {type}: {amount}'**
  String auditTransactionCreated(String type, String amount);

  /// No description provided for @auditTransactionUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تعديل عملية: {from} ← {to}'**
  String auditTransactionUpdated(String from, String to);

  /// No description provided for @auditTransactionDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حذف عملية: {amount}'**
  String auditTransactionDeleted(String amount);

  /// No description provided for @auditRecurringCreated.
  ///
  /// In ar, this message translates to:
  /// **'قاعدة تكرار جديدة: {name}'**
  String auditRecurringCreated(String name);

  /// No description provided for @auditRecurringDeleted.
  ///
  /// In ar, this message translates to:
  /// **'حذف قاعدة تكرار: {name}'**
  String auditRecurringDeleted(String name);

  /// No description provided for @receiptArchive.
  ///
  /// In ar, this message translates to:
  /// **'أرشيف الفواتير'**
  String get receiptArchive;

  /// No description provided for @captureReceipt.
  ///
  /// In ar, this message translates to:
  /// **'تصوير فاتورة'**
  String get captureReceipt;

  /// No description provided for @monthlyBurden.
  ///
  /// In ar, this message translates to:
  /// **'العبء الشهري'**
  String get monthlyBurden;

  /// No description provided for @yearlyBurden.
  ///
  /// In ar, this message translates to:
  /// **'العبء السنوي'**
  String get yearlyBurden;

  /// No description provided for @repaymentPlanTooltip.
  ///
  /// In ar, this message translates to:
  /// **'خطة سداد الديون'**
  String get repaymentPlanTooltip;

  /// No description provided for @exportTooltip.
  ///
  /// In ar, this message translates to:
  /// **'تصدير'**
  String get exportTooltip;

  /// No description provided for @shareDebtTooltip.
  ///
  /// In ar, this message translates to:
  /// **'شارك هذا الدَّين'**
  String get shareDebtTooltip;

  /// No description provided for @loadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل البيانات'**
  String get loadFailed;

  /// No description provided for @currencySuffix.
  ///
  /// In ar, this message translates to:
  /// **'د.أ'**
  String get currencySuffix;

  /// No description provided for @personNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: أحمد'**
  String get personNameHint;

  /// No description provided for @initialsHint.
  ///
  /// In ar, this message translates to:
  /// **'الحرفان الأولان من الاسم'**
  String get initialsHint;

  /// No description provided for @auditHistoryEmpty.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد سجل تدقيق بعد — بيظهر هون كل تعديل على بياناتك.'**
  String get auditHistoryEmpty;

  /// No description provided for @today.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get yesterday;

  /// No description provided for @unknownDate.
  ///
  /// In ar, this message translates to:
  /// **'غير معروف'**
  String get unknownDate;

  /// No description provided for @txTypeIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get txTypeIncome;

  /// No description provided for @txTypeExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get txTypeExpense;

  /// No description provided for @txTypeTransfer.
  ///
  /// In ar, this message translates to:
  /// **'تحويل'**
  String get txTypeTransfer;

  /// No description provided for @txTypeDebt.
  ///
  /// In ar, this message translates to:
  /// **'دَين'**
  String get txTypeDebt;

  /// No description provided for @txTypePayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة'**
  String get txTypePayment;

  /// No description provided for @directionOwedToMe.
  ///
  /// In ar, this message translates to:
  /// **'له'**
  String get directionOwedToMe;

  /// No description provided for @directionOwedByMe.
  ///
  /// In ar, this message translates to:
  /// **'عليه'**
  String get directionOwedByMe;

  /// No description provided for @thisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get thisMonth;

  /// No description provided for @income.
  ///
  /// In ar, this message translates to:
  /// **'الدخل'**
  String get income;

  /// No description provided for @expenses.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات'**
  String get expenses;

  /// No description provided for @netFlow.
  ///
  /// In ar, this message translates to:
  /// **'الصافي'**
  String get netFlow;

  /// No description provided for @aboutSection.
  ///
  /// In ar, this message translates to:
  /// **'حول التطبيق'**
  String get aboutSection;

  /// No description provided for @aboutVersion.
  ///
  /// In ar, this message translates to:
  /// **'النسخة'**
  String get aboutVersion;

  /// No description provided for @aboutDeveloper.
  ///
  /// In ar, this message translates to:
  /// **'تطوير'**
  String get aboutDeveloper;

  /// No description provided for @aboutCopyright.
  ///
  /// In ar, this message translates to:
  /// **'© {year} {developer} — كل الحقوق محفوظة.'**
  String aboutCopyright(String year, String developer);

  /// No description provided for @developedBy.
  ///
  /// In ar, this message translates to:
  /// **'تطوير {developer}'**
  String developedBy(String developer);

  /// No description provided for @platformCash.
  ///
  /// In ar, this message translates to:
  /// **'النقد'**
  String get platformCash;

  /// No description provided for @platformPeople.
  ///
  /// In ar, this message translates to:
  /// **'الأشخاص'**
  String get platformPeople;

  /// No description provided for @platformPlans.
  ///
  /// In ar, this message translates to:
  /// **'الخطط'**
  String get platformPlans;

  /// No description provided for @platformInvoices.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get platformInvoices;

  /// No description provided for @platformSavings.
  ///
  /// In ar, this message translates to:
  /// **'التوفير'**
  String get platformSavings;

  /// No description provided for @platformTransfers.
  ///
  /// In ar, this message translates to:
  /// **'التحويلات'**
  String get platformTransfers;

  /// No description provided for @platformBudget.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية'**
  String get platformBudget;

  /// No description provided for @platformSubscriptions.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات'**
  String get platformSubscriptions;

  /// No description provided for @platformWallet.
  ///
  /// In ar, this message translates to:
  /// **'المحفظة'**
  String get platformWallet;

  /// No description provided for @platformReports.
  ///
  /// In ar, this message translates to:
  /// **'التقارير'**
  String get platformReports;

  /// No description provided for @platformDebts.
  ///
  /// In ar, this message translates to:
  /// **'الديون'**
  String get platformDebts;

  /// No description provided for @platformGoals.
  ///
  /// In ar, this message translates to:
  /// **'الأهداف'**
  String get platformGoals;

  /// No description provided for @platformReceipts.
  ///
  /// In ar, this message translates to:
  /// **'الإيصالات'**
  String get platformReceipts;

  /// No description provided for @platformReminders.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get platformReminders;

  /// No description provided for @platformAccounts.
  ///
  /// In ar, this message translates to:
  /// **'الحسابات'**
  String get platformAccounts;

  /// No description provided for @onbNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get onbNext;

  /// No description provided for @onbStart.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الآن'**
  String get onbStart;

  /// No description provided for @onbHeadline1.
  ///
  /// In ar, this message translates to:
  /// **'كل ما لك وما عليك، في رقم واحد.'**
  String get onbHeadline1;

  /// No description provided for @onbPeopleTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأشخاص'**
  String get onbPeopleTitle;

  /// No description provided for @onbPeopleBody.
  ///
  /// In ar, this message translates to:
  /// **'تابع مين إلك عنده ومين إلك عليه، بالتفصيل.'**
  String get onbPeopleBody;

  /// No description provided for @onbMoneyTitle.
  ///
  /// In ar, this message translates to:
  /// **'المال'**
  String get onbMoneyTitle;

  /// No description provided for @onbMoneyBody.
  ///
  /// In ar, this message translates to:
  /// **'مصروفاتك، دخلك، وحساباتك بمكان واحد.'**
  String get onbMoneyBody;

  /// No description provided for @onbPlansTitle.
  ///
  /// In ar, this message translates to:
  /// **'الخطط'**
  String get onbPlansTitle;

  /// No description provided for @onbPlansBody.
  ///
  /// In ar, this message translates to:
  /// **'فواتير، اشتراكات، ميزانيات، وأهداف — كلها مجدولة.'**
  String get onbPlansBody;

  /// No description provided for @onbHeadline2.
  ///
  /// In ar, this message translates to:
  /// **'الديون بين الناس\nلها دفتر خاص.'**
  String get onbHeadline2;

  /// No description provided for @onbBody2.
  ///
  /// In ar, this message translates to:
  /// **'سلفة لصديق، حصّة إيجار، قرض من الأهل — كلها تُسجَّل باسم الشخص، لا كمصروف عابر.'**
  String get onbBody2;

  /// No description provided for @onbRemindersTitle.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات'**
  String get onbRemindersTitle;

  /// No description provided for @onbRemindersBody.
  ///
  /// In ar, this message translates to:
  /// **'تذكيرات قبل موعد الاستحقاق، لك ولهم.'**
  String get onbRemindersBody;

  /// No description provided for @onbFullLogTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل كامل'**
  String get onbFullLogTitle;

  /// No description provided for @onbFullLogBody.
  ///
  /// In ar, this message translates to:
  /// **'كل دفعة تُسجَّل، حتى تصل التسوية الكاملة.'**
  String get onbFullLogBody;

  /// No description provided for @onbSampleName1.
  ///
  /// In ar, this message translates to:
  /// **'رامي مقدادي'**
  String get onbSampleName1;

  /// No description provided for @onbSampleOwesYou.
  ///
  /// In ar, this message translates to:
  /// **'يدين لك'**
  String get onbSampleOwesYou;

  /// No description provided for @onbSampleName2.
  ///
  /// In ar, this message translates to:
  /// **'لينا خوري'**
  String get onbSampleName2;

  /// No description provided for @onbSampleYouOwe.
  ///
  /// In ar, this message translates to:
  /// **'تدين لها'**
  String get onbSampleYouOwe;

  /// No description provided for @onbHeadline3.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك\nتبقى عندك.'**
  String get onbHeadline3;

  /// No description provided for @onbBody3.
  ///
  /// In ar, this message translates to:
  /// **'ذمّة تعمل كاملة بدون حساب. تسجيل الدخول اختياري، وفائدته الوحيدة هي المزامنة بين أجهزتك.'**
  String get onbBody3;

  /// No description provided for @onbPrivacy1.
  ///
  /// In ar, this message translates to:
  /// **'كل شيء محفوظ على الجهاز أولاً.'**
  String get onbPrivacy1;

  /// No description provided for @onbPrivacy2.
  ///
  /// In ar, this message translates to:
  /// **'قفل بالبصمة، وإخفاء فوري لكل المبالغ.'**
  String get onbPrivacy2;

  /// No description provided for @onbPrivacy3.
  ///
  /// In ar, this message translates to:
  /// **'تصدير نسخة كاملة في أي وقت.'**
  String get onbPrivacy3;

  /// No description provided for @onbCashInAccounts.
  ///
  /// In ar, this message translates to:
  /// **'النقد في حساباتك'**
  String get onbCashInAccounts;

  /// No description provided for @onbPlusOwedToYou.
  ///
  /// In ar, this message translates to:
  /// **'+ ما لك عند الناس'**
  String get onbPlusOwedToYou;

  /// No description provided for @onbMinusYouOwe.
  ///
  /// In ar, this message translates to:
  /// **'− ما عليك للناس'**
  String get onbMinusYouOwe;

  /// No description provided for @onbNetPosition.
  ///
  /// In ar, this message translates to:
  /// **'صافي الموقف'**
  String get onbNetPosition;

  /// No description provided for @onbStepOneOfThree.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة 1 من 3'**
  String get onbStepOneOfThree;

  /// No description provided for @onbHowWillYouUse.
  ///
  /// In ar, this message translates to:
  /// **'كيف ستستخدم ذمّة؟'**
  String get onbHowWillYouUse;

  /// No description provided for @onbChangeLater.
  ///
  /// In ar, this message translates to:
  /// **'يمكنك تغيير هذا لاحقاً من الإعدادات.'**
  String get onbChangeLater;

  /// No description provided for @onbIndividualTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب فردي'**
  String get onbIndividualTitle;

  /// No description provided for @onbIndividualBody.
  ///
  /// In ar, this message translates to:
  /// **'لتتبّع مصاريفك، والديون بينك وبين من تعرف — سلفة، حصّة إيجار، قرض.'**
  String get onbIndividualBody;

  /// No description provided for @onbTagPeople.
  ///
  /// In ar, this message translates to:
  /// **'الناس'**
  String get onbTagPeople;

  /// No description provided for @onbTagExpenses.
  ///
  /// In ar, this message translates to:
  /// **'المصاريف'**
  String get onbTagExpenses;

  /// No description provided for @onbTagBudgets.
  ///
  /// In ar, this message translates to:
  /// **'الميزانيات'**
  String get onbTagBudgets;

  /// No description provided for @onbBusinessTitle.
  ///
  /// In ar, this message translates to:
  /// **'حساب منشأة'**
  String get onbBusinessTitle;

  /// No description provided for @onbBusinessBody.
  ///
  /// In ar, this message translates to:
  /// **'لإدارة ذمم العملاء والموردين، والفواتير الضريبية، وفريق العمل.'**
  String get onbBusinessBody;

  /// No description provided for @onbTagCustomers.
  ///
  /// In ar, this message translates to:
  /// **'العملاء والموردون'**
  String get onbTagCustomers;

  /// No description provided for @onbTagTaxInvoices.
  ///
  /// In ar, this message translates to:
  /// **'فواتير ضريبية'**
  String get onbTagTaxInvoices;

  /// No description provided for @onbTagTeam.
  ///
  /// In ar, this message translates to:
  /// **'فريق وصلاحيات'**
  String get onbTagTeam;

  /// No description provided for @onbContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get onbContinue;

  /// No description provided for @insightsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الرؤى'**
  String get insightsTitle;

  /// No description provided for @insightsSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'افهم اتجاه أموالك'**
  String get insightsSubtitle;

  /// No description provided for @cashFlowForecast.
  ///
  /// In ar, this message translates to:
  /// **'توقّع التدفق النقدي'**
  String get cashFlowForecast;

  /// No description provided for @monthlyReport.
  ///
  /// In ar, this message translates to:
  /// **'التقرير الشهري'**
  String get monthlyReport;

  /// No description provided for @insightsLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر تحميل الرؤى'**
  String get insightsLoadFailed;

  /// No description provided for @netPositionTrend.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه صافي المركز'**
  String get netPositionTrend;

  /// No description provided for @lastNMonths.
  ///
  /// In ar, this message translates to:
  /// **'آخر {count} أشهر'**
  String lastNMonths(String count);

  /// No description provided for @expensesByCategory.
  ///
  /// In ar, this message translates to:
  /// **'المصروفات حسب التصنيف'**
  String get expensesByCategory;

  /// No description provided for @subscriptionBurden.
  ///
  /// In ar, this message translates to:
  /// **'عبء الاشتراكات'**
  String get subscriptionBurden;

  /// No description provided for @monthlyYearlyCost.
  ///
  /// In ar, this message translates to:
  /// **'{monthly} شهرياً • {yearly} سنوياً'**
  String monthlyYearlyCost(String monthly, String yearly);

  /// No description provided for @upcomingBillsTitle.
  ///
  /// In ar, this message translates to:
  /// **'لديك فواتير قادمة'**
  String get upcomingBillsTitle;

  /// No description provided for @upcomingBillsBody.
  ///
  /// In ar, this message translates to:
  /// **'راجع التزاماتك قبل موعدها.'**
  String get upcomingBillsBody;

  /// No description provided for @monthlySubsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكاتك الشهرية {amount}'**
  String monthlySubsTitle(String amount);

  /// No description provided for @monthlySubsBody.
  ///
  /// In ar, this message translates to:
  /// **'تابع الالتزامات المتكررة.'**
  String get monthlySubsBody;

  /// No description provided for @insightsEmptyHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف دخلاً أو مصروفاً حتى تظهر رؤى مفيدة.'**
  String get insightsEmptyHint;

  /// No description provided for @financialHealth.
  ///
  /// In ar, this message translates to:
  /// **'الصحة المالية'**
  String get financialHealth;

  /// No description provided for @healthGood.
  ///
  /// In ar, this message translates to:
  /// **'جيدة'**
  String get healthGood;

  /// No description provided for @healthNeedsAttention.
  ///
  /// In ar, this message translates to:
  /// **'تحتاج انتباهاً'**
  String get healthNeedsAttention;

  /// No description provided for @healthDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'مؤشر تقريبي مبني على دخلك ومصروفاتك والتزاماتك القادمة ووضع ديونك والتزامك بميزانياتك وأهدافك — وليس تقييماً موضوعياً لوضعك المالي.'**
  String get healthDisclaimer;

  /// No description provided for @sharedDebts.
  ///
  /// In ar, this message translates to:
  /// **'الدَّيون المشتركة'**
  String get sharedDebts;

  /// No description provided for @sharedDebtNeedsAuth.
  ///
  /// In ar, this message translates to:
  /// **'الدَّين المشترك يحتاج تسجيل دخول ومزامنة سحابية فعّالة.'**
  String get sharedDebtNeedsAuth;

  /// No description provided for @incomingInvites.
  ///
  /// In ar, this message translates to:
  /// **'دعوات واردة'**
  String get incomingInvites;

  /// No description provided for @yourSharedDebts.
  ///
  /// In ar, this message translates to:
  /// **'دَيونك المشتركة'**
  String get yourSharedDebts;

  /// No description provided for @noSharedDebtsYet.
  ///
  /// In ar, this message translates to:
  /// **'ما في دَيون مشتركة بعد. شارك دَيناً من تفاصيل أي شخص بقائمة ذمّتك.'**
  String get noSharedDebtsYet;

  /// No description provided for @shareDebtInvite.
  ///
  /// In ar, this message translates to:
  /// **'دعوة لمشاركة دَين'**
  String get shareDebtInvite;

  /// No description provided for @inviteFrom.
  ///
  /// In ar, this message translates to:
  /// **'دعوة من {name}'**
  String inviteFrom(String name);

  /// No description provided for @sharedDebtScopeNote.
  ///
  /// In ar, this message translates to:
  /// **'رح تُشارَك بس بيانات هذا الدَّين وسجل دفعاته — باقي بياناتك المالية تضل خاصة.'**
  String get sharedDebtScopeNote;

  /// No description provided for @decline.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get decline;

  /// No description provided for @accept.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get accept;

  /// No description provided for @acceptInviteFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر قبول الدعوة، حاول مرة أخرى'**
  String get acceptInviteFailed;

  /// No description provided for @awaitingInviteAcceptance.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار قبول الدعوة'**
  String get awaitingInviteAcceptance;

  /// No description provided for @remainingAmount.
  ///
  /// In ar, this message translates to:
  /// **'المتبقي: {amount}'**
  String remainingAmount(String amount);

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @noNotificationsYet.
  ///
  /// In ar, this message translates to:
  /// **'ما في إشعارات بعد. أي دعوة دَين مشترك بتوصلك أو بترد عليها بتظهر هون.'**
  String get noNotificationsYet;

  /// No description provided for @notifInviteReceived.
  ///
  /// In ar, this message translates to:
  /// **'دعوة لمشاركة دَين{suffix}'**
  String notifInviteReceived(String suffix);

  /// No description provided for @notifInviteAccepted.
  ///
  /// In ar, this message translates to:
  /// **'قُبلت دعوتك لمشاركة الدَّين{suffix}'**
  String notifInviteAccepted(String suffix);

  /// No description provided for @notifInviteDeclined.
  ///
  /// In ar, this message translates to:
  /// **'رُفضت دعوتك لمشاركة الدَّين{suffix}'**
  String notifInviteDeclined(String suffix);

  /// No description provided for @authTagline.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك لحفظ بياناتك'**
  String get authTagline;

  /// No description provided for @continueWithGoogle.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة باستخدام Google'**
  String get continueWithGoogle;

  /// No description provided for @continueWithApple.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة باستخدام Apple'**
  String get continueWithApple;

  /// No description provided for @continueWithoutAccount.
  ///
  /// In ar, this message translates to:
  /// **'المتابعة بدون حساب'**
  String get continueWithoutAccount;

  /// No description provided for @guestDataNote.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك تبقى محفوظة على هذا الجهاز فقط إلى أن تسجّل دخولك'**
  String get guestDataNote;

  /// No description provided for @companyProfile.
  ///
  /// In ar, this message translates to:
  /// **'بيانات المنشأة'**
  String get companyProfile;

  /// No description provided for @addTaxId.
  ///
  /// In ar, this message translates to:
  /// **'أضف الرقم الضريبي'**
  String get addTaxId;

  /// No description provided for @taxIdLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرقم الضريبي: {id}'**
  String taxIdLabel(String id);

  /// No description provided for @teamAndPermissions.
  ///
  /// In ar, this message translates to:
  /// **'الفريق والصلاحيات'**
  String get teamAndPermissions;

  /// No description provided for @taxAndCurrency.
  ///
  /// In ar, this message translates to:
  /// **'الضريبة والعملة'**
  String get taxAndCurrency;

  /// No description provided for @invoiceNumbering.
  ///
  /// In ar, this message translates to:
  /// **'ترقيم الفواتير وقالبها'**
  String get invoiceNumbering;

  /// No description provided for @switchModeKeepsData.
  ///
  /// In ar, this message translates to:
  /// **'تبقى بيانات المنشأة محفوظة — يمكنك التحويل مرة أخرى في أي وقت بلا فقدان أي شيء.'**
  String get switchModeKeepsData;

  /// No description provided for @switchAction.
  ///
  /// In ar, this message translates to:
  /// **'تحويل'**
  String get switchAction;

  /// No description provided for @deleteCountsWarning.
  ///
  /// In ar, this message translates to:
  /// **'سيُحذف {people} شخصاً و{transactions} حركة ولا يمكن التراجع.'**
  String deleteCountsWarning(String people, String transactions);

  /// No description provided for @searchByMerchant.
  ///
  /// In ar, this message translates to:
  /// **'ابحث باسم التاجر'**
  String get searchByMerchant;

  /// No description provided for @captureAction.
  ///
  /// In ar, this message translates to:
  /// **'تصوير'**
  String get captureAction;

  /// No description provided for @receiptsLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الفواتير'**
  String get receiptsLoadFailed;

  /// No description provided for @unlinkedFilter.
  ///
  /// In ar, this message translates to:
  /// **'غير مربوطة'**
  String get unlinkedFilter;

  /// No description provided for @receiptsThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'{count} فاتورة هذا الشهر'**
  String receiptsThisMonth(String count);

  /// No description provided for @noReceiptsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير مصوّرة بعد'**
  String get noReceiptsYet;

  /// No description provided for @noReceiptsHint.
  ///
  /// In ar, this message translates to:
  /// **'صوّر فاتورتك الأولى وخلّي التطبيق يقرأها لك.'**
  String get noReceiptsHint;

  /// No description provided for @proTitle.
  ///
  /// In ar, this message translates to:
  /// **'ذمّتي Pro'**
  String get proTitle;

  /// No description provided for @proBrand.
  ///
  /// In ar, this message translates to:
  /// **'ذمّة برو'**
  String get proBrand;

  /// No description provided for @subsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات غير متاحة حالياً. تأكد من إعداد RevenueCat وإعادة بناء التطبيق.'**
  String get subsUnavailable;

  /// No description provided for @subActivated.
  ///
  /// In ar, this message translates to:
  /// **'تم تفعيل اشتراكك، شكراً لك'**
  String get subActivated;

  /// No description provided for @purchaseFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إتمام العملية، حاول مرة أخرى'**
  String get purchaseFailed;

  /// No description provided for @subRestored.
  ///
  /// In ar, this message translates to:
  /// **'تمت استعادة اشتراكك'**
  String get subRestored;

  /// No description provided for @noPriorSub.
  ///
  /// In ar, this message translates to:
  /// **'ما لقينا اشتراكاً سابقاً على هذا الحساب'**
  String get noPriorSub;

  /// No description provided for @proTagline.
  ///
  /// In ar, this message translates to:
  /// **'بياناتك محفوظة ومتزامنة على كل أجهزتك'**
  String get proTagline;

  /// No description provided for @subscribeNow.
  ///
  /// In ar, this message translates to:
  /// **'اشترك الآن'**
  String get subscribeNow;

  /// No description provided for @restorePurchases.
  ///
  /// In ar, this message translates to:
  /// **'استعادة المشتريات'**
  String get restorePurchases;

  /// No description provided for @renewalCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ألغيت التجديد. اشتراكك بيضل شغّال لنهاية المدة، وبياناتك بتضل محفوظة بعدها.'**
  String get renewalCancelled;

  /// No description provided for @manageSubscription.
  ///
  /// In ar, this message translates to:
  /// **'إدارة الاشتراك'**
  String get manageSubscription;

  /// No description provided for @manageSubHint.
  ///
  /// In ar, this message translates to:
  /// **'تشمل تغيير الخطة، والإلغاء، وتواصل الدعم'**
  String get manageSubHint;

  /// No description provided for @planLifetime.
  ///
  /// In ar, this message translates to:
  /// **'مدى الحياة'**
  String get planLifetime;

  /// No description provided for @planYearly.
  ///
  /// In ar, this message translates to:
  /// **'الخطة السنوية'**
  String get planYearly;

  /// No description provided for @planMonthly.
  ///
  /// In ar, this message translates to:
  /// **'الخطة الشهرية'**
  String get planMonthly;

  /// No description provided for @planPro.
  ///
  /// In ar, this message translates to:
  /// **'خطة Pro'**
  String get planPro;

  /// No description provided for @statusTrial.
  ///
  /// In ar, this message translates to:
  /// **'تجريبي'**
  String get statusTrial;

  /// No description provided for @statusActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get statusActive;

  /// No description provided for @statusCancelled.
  ///
  /// In ar, this message translates to:
  /// **'ملغى'**
  String get statusCancelled;

  /// No description provided for @renewsOn.
  ///
  /// In ar, this message translates to:
  /// **'يتجدد في'**
  String get renewsOn;

  /// No description provided for @yourUsage.
  ///
  /// In ar, this message translates to:
  /// **'استخدامك'**
  String get yourUsage;

  /// No description provided for @invoicesThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة هذا الشهر'**
  String get invoicesThisMonth;

  /// No description provided for @totalArchivedInvoices.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي الفواتير المؤرشفة'**
  String get totalArchivedInvoices;

  /// No description provided for @invoiceHistory.
  ///
  /// In ar, this message translates to:
  /// **'سجلّ الفواتير'**
  String get invoiceHistory;

  /// No description provided for @receivablesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الذمم'**
  String get receivablesTitle;

  /// No description provided for @customersAndSuppliers.
  ///
  /// In ar, this message translates to:
  /// **'العملاء والموردون'**
  String get customersAndSuppliers;

  /// No description provided for @agingReport.
  ///
  /// In ar, this message translates to:
  /// **'تقرير الذمم'**
  String get agingReport;

  /// No description provided for @customersTab.
  ///
  /// In ar, this message translates to:
  /// **'العملاء'**
  String get customersTab;

  /// No description provided for @suppliersTab.
  ///
  /// In ar, this message translates to:
  /// **'الموردون'**
  String get suppliersTab;

  /// No description provided for @searchByName.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالاسم'**
  String get searchByName;

  /// No description provided for @filterOverdue.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get filterOverdue;

  /// No description provided for @filterSettledF.
  ///
  /// In ar, this message translates to:
  /// **'مُسوّاة'**
  String get filterSettledF;

  /// No description provided for @noCustomersYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد عملاء بعد'**
  String get noCustomersYet;

  /// No description provided for @noSuppliersYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد موردون بعد'**
  String get noSuppliersYet;

  /// No description provided for @noInvoicesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير بعد'**
  String get noInvoicesYet;

  /// No description provided for @invCountOverdue.
  ///
  /// In ar, this message translates to:
  /// **'{count} فاتورة • متأخرة {days} يوماً'**
  String invCountOverdue(String count, String days);

  /// No description provided for @invCountSettled.
  ///
  /// In ar, this message translates to:
  /// **'{count} فاتورة • مُسوّى'**
  String invCountSettled(String count);

  /// No description provided for @invCountDue.
  ///
  /// In ar, this message translates to:
  /// **'{count} فاتورة • يستحق {date}'**
  String invCountDue(String count, String date);

  /// No description provided for @invCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} فاتورة'**
  String invCount(String count);

  /// No description provided for @invoicesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفواتير'**
  String get invoicesTitle;

  /// No description provided for @allCompanyInvoices.
  ///
  /// In ar, this message translates to:
  /// **'كل فواتير المنشأة'**
  String get allCompanyInvoices;

  /// No description provided for @filterDrafts.
  ///
  /// In ar, this message translates to:
  /// **'مسودات'**
  String get filterDrafts;

  /// No description provided for @filterOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get filterOpen;

  /// No description provided for @filterPaid.
  ///
  /// In ar, this message translates to:
  /// **'مسدَّدة'**
  String get filterPaid;

  /// No description provided for @noInvoicesForFilter.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير بهذا الفلتر'**
  String get noInvoicesForFilter;

  /// No description provided for @statusDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get statusDraft;

  /// No description provided for @statusPaid.
  ///
  /// In ar, this message translates to:
  /// **'مسدَّدة'**
  String get statusPaid;

  /// No description provided for @statusOpen.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة'**
  String get statusOpen;

  /// No description provided for @statusOverdueDays.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة {days} يوماً'**
  String statusOverdueDays(String days);

  /// No description provided for @newInvoice.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة جديدة'**
  String get newInvoice;

  /// No description provided for @myCompany.
  ///
  /// In ar, this message translates to:
  /// **'منشأتي'**
  String get myCompany;

  /// No description provided for @homeTab.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get homeTab;

  /// No description provided for @businessLabel.
  ///
  /// In ar, this message translates to:
  /// **'أعمال'**
  String get businessLabel;

  /// No description provided for @debitLabel.
  ///
  /// In ar, this message translates to:
  /// **'مدينة'**
  String get debitLabel;

  /// No description provided for @creditLabel.
  ///
  /// In ar, this message translates to:
  /// **'دائنة'**
  String get creditLabel;

  /// No description provided for @latestInvoices.
  ///
  /// In ar, this message translates to:
  /// **'آخر الفواتير'**
  String get latestInvoices;

  /// No description provided for @noInvoicesHint.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد فواتير بعد — أنشئ أول فاتورة من الزر أدناه.'**
  String get noInvoicesHint;

  /// No description provided for @companyNetPosition.
  ///
  /// In ar, this message translates to:
  /// **'صافي مركز المنشأة'**
  String get companyNetPosition;

  /// No description provided for @companyNetHint.
  ///
  /// In ar, this message translates to:
  /// **'النقد، زائد ذمم العملاء، ناقص ذمم الموردين.'**
  String get companyNetHint;

  /// No description provided for @overdueInvoicesValue.
  ///
  /// In ar, this message translates to:
  /// **'{count} فاتورة متأخرة بقيمة {amount}'**
  String overdueInvoicesValue(String count, String amount);

  /// No description provided for @viewReport.
  ///
  /// In ar, this message translates to:
  /// **'عرض التقرير'**
  String get viewReport;

  /// No description provided for @showArchivedCategories.
  ///
  /// In ar, this message translates to:
  /// **'إظهار التصنيفات المؤرشفة'**
  String get showArchivedCategories;

  /// No description provided for @noCategoriesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد تصنيفات بعد — أضف أول تصنيف لك.'**
  String get noCategoriesYet;

  /// No description provided for @editAction.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get editAction;

  /// No description provided for @archiveAction.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة'**
  String get archiveAction;

  /// No description provided for @unarchiveAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الأرشفة'**
  String get unarchiveAction;

  /// No description provided for @addCategory.
  ///
  /// In ar, this message translates to:
  /// **'إضافة تصنيف'**
  String get addCategory;

  /// No description provided for @editCategory.
  ///
  /// In ar, this message translates to:
  /// **'تعديل التصنيف'**
  String get editCategory;

  /// No description provided for @typeExpense.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get typeExpense;

  /// No description provided for @typeIncome.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get typeIncome;

  /// No description provided for @typeBoth.
  ///
  /// In ar, this message translates to:
  /// **'كلاهما'**
  String get typeBoth;

  /// No description provided for @typeIncomeExpense.
  ///
  /// In ar, this message translates to:
  /// **'دخل ومصروف'**
  String get typeIncomeExpense;

  /// No description provided for @noTemplatesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد قوالب بعد — أضف قالباً لعملية متكررة لإنشائها بضغطة واحدة.'**
  String get noTemplatesYet;

  /// No description provided for @deleteTemplate.
  ///
  /// In ar, this message translates to:
  /// **'حذف القالب'**
  String get deleteTemplate;

  /// No description provided for @addTemplate.
  ///
  /// In ar, this message translates to:
  /// **'إضافة قالب'**
  String get addTemplate;

  /// No description provided for @templateName.
  ///
  /// In ar, this message translates to:
  /// **'اسم القالب'**
  String get templateName;

  /// No description provided for @noteOptional.
  ///
  /// In ar, this message translates to:
  /// **'الملاحظة (اختياري)'**
  String get noteOptional;

  /// No description provided for @enterAmountAboveZero.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً أكبر من صفر'**
  String get enterAmountAboveZero;

  /// No description provided for @forecastFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذر بناء التوقّع'**
  String get forecastFailed;

  /// No description provided for @forecastDisclaimer.
  ///
  /// In ar, this message translates to:
  /// **'هذا توقّع تقديري فقط، مبني على رصيدك الحالي والتزاماتك المعروفة (فواتير غير مدفوعة، اشتراكات نشطة، عمليات متكررة). لا يشمل أي دخل أو مصروف غير متوقَّع، وليس ضماناً لما سيحصل فعلاً.'**
  String get forecastDisclaimer;

  /// No description provided for @days30.
  ///
  /// In ar, this message translates to:
  /// **'30 يوم'**
  String get days30;

  /// No description provided for @days60.
  ///
  /// In ar, this message translates to:
  /// **'60 يوم'**
  String get days60;

  /// No description provided for @days90.
  ///
  /// In ar, this message translates to:
  /// **'90 يوم'**
  String get days90;

  /// No description provided for @projectedBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المتوقَّع'**
  String get projectedBalance;

  /// No description provided for @currentBalance.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الحالي'**
  String get currentBalance;

  /// No description provided for @projectedAfterDays.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المتوقَّع بعد {days} يوم'**
  String projectedAfterDays(String days);

  /// No description provided for @balanceMayGoNegative.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد متوقَّع يصير سالباً'**
  String get balanceMayGoNegative;

  /// No description provided for @negativeBalanceHint.
  ///
  /// In ar, this message translates to:
  /// **'بحسب التزاماتك الحالية، الرصيد ممكن ينزل تحت الصفر بتاريخ {date}.'**
  String negativeBalanceHint(String date);

  /// No description provided for @noCommitmentsInPeriod.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد التزامات معروفة ضمن هذه الفترة.'**
  String get noCommitmentsInPeriod;

  /// No description provided for @expectedCommitments.
  ///
  /// In ar, this message translates to:
  /// **'الالتزامات المتوقَّعة'**
  String get expectedCommitments;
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
