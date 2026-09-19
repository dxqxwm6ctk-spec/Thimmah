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
  /// **'إضافة حساب'**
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
