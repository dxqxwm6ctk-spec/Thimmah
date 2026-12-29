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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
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

  /// No description provided for @profileScreenTitle.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get profileScreenTitle;

  /// No description provided for @profilePhotoHint.
  ///
  /// In ar, this message translates to:
  /// **'اضغط لتغيير الصورة'**
  String get profilePhotoHint;

  /// No description provided for @profileNameLabel.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get profileNameLabel;

  /// No description provided for @profileNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسمك'**
  String get profileNameHint;

  /// No description provided for @profilePhoneLabel.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get profilePhoneLabel;

  /// No description provided for @profilePhoneHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: 0790000000'**
  String get profilePhoneHint;

  /// No description provided for @profileEmailLabel.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get profileEmailLabel;

  /// No description provided for @profileEmailReadOnlyHint.
  ///
  /// In ar, this message translates to:
  /// **'مرتبط بحساب الدخول، لا يمكن تغييره هنا'**
  String get profileEmailReadOnlyHint;

  /// No description provided for @profileSaveAction.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get profileSaveAction;

  /// No description provided for @profileSavedMessage.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ الملف الشخصي'**
  String get profileSavedMessage;

  /// No description provided for @profileSaveFailedMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر حفظ الملف الشخصي، حاول مرة أخرى'**
  String get profileSaveFailedMessage;

  /// No description provided for @profilePhotoUploadFailedMessage.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر رفع الصورة، حاول مرة أخرى'**
  String get profilePhotoUploadFailedMessage;

  /// No description provided for @profileNameRequiredMessage.
  ///
  /// In ar, this message translates to:
  /// **'الاسم مطلوب'**
  String get profileNameRequiredMessage;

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

  /// No description provided for @savingsCircles.
  ///
  /// In ar, this message translates to:
  /// **'الجمعيات'**
  String get savingsCircles;

  /// No description provided for @savingsCircleLabel.
  ///
  /// In ar, this message translates to:
  /// **'جمعية'**
  String get savingsCircleLabel;

  /// No description provided for @calendarExpenseLabel.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get calendarExpenseLabel;

  /// No description provided for @calendarIncomeLabel.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get calendarIncomeLabel;

  /// No description provided for @calendarPaidBadge.
  ///
  /// In ar, this message translates to:
  /// **'مدفوعة'**
  String get calendarPaidBadge;

  /// No description provided for @calendarDayEmpty.
  ///
  /// In ar, this message translates to:
  /// **'ما في شي بهاليوم'**
  String get calendarDayEmpty;

  /// No description provided for @calendarMonthSpent.
  ///
  /// In ar, this message translates to:
  /// **'صرفت'**
  String get calendarMonthSpent;

  /// No description provided for @calendarMonthEarned.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get calendarMonthEarned;

  /// No description provided for @calendarMonthUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'مستحقات'**
  String get calendarMonthUpcoming;

  /// No description provided for @paymentMessages.
  ///
  /// In ar, this message translates to:
  /// **'رسائل الدفع'**
  String get paymentMessages;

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
  /// **'ديونك، إيجاراتك، ومساحاتك المشتركة'**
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
  /// **'ذمّة برو'**
  String get proTitle;

  /// No description provided for @proBrand.
  ///
  /// In ar, this message translates to:
  /// **'ذمّة برو'**
  String get proBrand;

  /// No description provided for @subsUnavailable.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات غير متاحة حالياً. تأكد من الإنترنت وجرّب بعد شوي.'**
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
  /// **'مصاريفك بتتسجّل لحالها، وتقاريرك وخططك جاهزة'**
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
  /// **'نهاية الفترة الحالية'**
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

  /// No description provided for @reconcileBalanceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسوية الرصيد'**
  String get reconcileBalanceTitle;

  /// No description provided for @selectAccount.
  ///
  /// In ar, this message translates to:
  /// **'اختر الحساب'**
  String get selectAccount;

  /// No description provided for @recordedBalanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد المسجَّل'**
  String get recordedBalanceLabel;

  /// No description provided for @actualBalanceLabel.
  ///
  /// In ar, this message translates to:
  /// **'الرصيد الفعلي'**
  String get actualBalanceLabel;

  /// No description provided for @reconcileIncomeAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بالزيادة (قيد دخل)'**
  String get reconcileIncomeAdjustment;

  /// No description provided for @reconcileExpenseAdjustment.
  ///
  /// In ar, this message translates to:
  /// **'تعديل بالنقص (قيد مصروف)'**
  String get reconcileExpenseAdjustment;

  /// No description provided for @reconcileAdjustmentDetails.
  ///
  /// In ar, this message translates to:
  /// **'سيُنشأ قيد تسوية بقيمة {amount} لتسوية الرصيد'**
  String reconcileAdjustmentDetails(String amount);

  /// No description provided for @reconciliationSuccessMessage.
  ///
  /// In ar, this message translates to:
  /// **'تمّت تسوية الرصيد بنجاح'**
  String get reconciliationSuccessMessage;

  /// No description provided for @confirmReconciliationButton.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد تسوية الرصيد'**
  String get confirmReconciliationButton;

  /// No description provided for @noAccountsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد حسابات مضافة بعد'**
  String get noAccountsYet;

  /// No description provided for @addExpenseSheetTitle.
  ///
  /// In ar, this message translates to:
  /// **'مصروف جديد'**
  String get addExpenseSheetTitle;

  /// No description provided for @deleteAccountConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب نهائياً'**
  String get deleteAccountConfirmTitle;

  /// No description provided for @deleteAccountTypeConfirmHint.
  ///
  /// In ar, this message translates to:
  /// **'اكتب «حذف» للتأكيد'**
  String get deleteAccountTypeConfirmHint;

  /// No description provided for @confirmDeleteForever.
  ///
  /// In ar, this message translates to:
  /// **'حذف الحساب بشكل دائم'**
  String get confirmDeleteForever;

  /// No description provided for @rentInDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =0{اليوم} =1{غداً} =2{بعد يومين} few{بعد {count} أيام} many{بعد {count} يوماً} other{بعد {count} يوم}}'**
  String rentInDays(num count);

  /// No description provided for @rentDaysLate.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{متأخر يوماً} =2{متأخر يومين} few{متأخر {count} أيام} many{متأخر {count} يوماً} other{متأخر {count} يوم}}'**
  String rentDaysLate(num count);

  /// No description provided for @rentMonthsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{شهر واحد} =2{شهران} few{{count} أشهر} many{{count} شهراً} other{{count} شهر}}'**
  String rentMonthsCount(num count);

  /// No description provided for @rentPaymentsCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{دفعة واحدة} =2{دفعتين} few{{count} دفعات} many{{count} دفعة} other{{count} دفعة}}'**
  String rentPaymentsCount(num count);

  /// No description provided for @rentPropertyApartment.
  ///
  /// In ar, this message translates to:
  /// **'شقة'**
  String get rentPropertyApartment;

  /// No description provided for @rentPropertyHouse.
  ///
  /// In ar, this message translates to:
  /// **'منزل'**
  String get rentPropertyHouse;

  /// No description provided for @rentPropertyOffice.
  ///
  /// In ar, this message translates to:
  /// **'مكتب'**
  String get rentPropertyOffice;

  /// No description provided for @rentPropertyShop.
  ///
  /// In ar, this message translates to:
  /// **'محل'**
  String get rentPropertyShop;

  /// No description provided for @rentPropertyOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get rentPropertyOther;

  /// No description provided for @rentMethodCash.
  ///
  /// In ar, this message translates to:
  /// **'نقداً'**
  String get rentMethodCash;

  /// No description provided for @rentMethodBankTransfer.
  ///
  /// In ar, this message translates to:
  /// **'تحويل بنكي'**
  String get rentMethodBankTransfer;

  /// No description provided for @rentMethodCheque.
  ///
  /// In ar, this message translates to:
  /// **'شيك'**
  String get rentMethodCheque;

  /// No description provided for @rentStatusPaidShort.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع ✓'**
  String get rentStatusPaidShort;

  /// No description provided for @rentStatusAwaiting.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التأكيد'**
  String get rentStatusAwaiting;

  /// No description provided for @rentStatusUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادم'**
  String get rentStatusUpcoming;

  /// No description provided for @rentLinePaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع · {date}'**
  String rentLinePaid(String date);

  /// No description provided for @rentLineAwaitingLandlord.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار تأكيد المؤجّر · {date}'**
  String rentLineAwaitingLandlord(String date);

  /// No description provided for @rentLineDueSoon.
  ///
  /// In ar, this message translates to:
  /// **'مستحق قريباً · {date}'**
  String rentLineDueSoon(String date);

  /// No description provided for @rentLineUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادم · {date}'**
  String rentLineUpcoming(String date);

  /// No description provided for @rentOptional.
  ///
  /// In ar, this message translates to:
  /// **'اختياري'**
  String get rentOptional;

  /// No description provided for @rentGenericError.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر إتمام العملية، حاول مرة أخرى'**
  String get rentGenericError;

  /// No description provided for @rentTitle.
  ///
  /// In ar, this message translates to:
  /// **'الإيجارات'**
  String get rentTitle;

  /// No description provided for @rentHaveInviteCode.
  ///
  /// In ar, this message translates to:
  /// **'لديّ رمز دعوة'**
  String get rentHaveInviteCode;

  /// No description provided for @rentNew.
  ///
  /// In ar, this message translates to:
  /// **'إيجار جديد'**
  String get rentNew;

  /// No description provided for @rentEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بإضافة أول إيجار لك'**
  String get rentEmptyTitle;

  /// No description provided for @rentEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'نحسب الدفعات الشهرية تلقائياً، ونذكّرك قبل كل موعد.'**
  String get rentEmptyBody;

  /// No description provided for @rentAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة إيجار'**
  String get rentAdd;

  /// No description provided for @rentHaveLandlordCode.
  ///
  /// In ar, this message translates to:
  /// **'لديك رمز دعوة من المؤجّر؟'**
  String get rentHaveLandlordCode;

  /// No description provided for @rentLandlordQuestion.
  ///
  /// In ar, this message translates to:
  /// **'مؤجّر؟'**
  String get rentLandlordQuestion;

  /// No description provided for @rentLandlordPitch.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع عقاراتك ومن دفع ومن تأخّر. الدفعات تدخل «المال» كدخل.'**
  String get rentLandlordPitch;

  /// No description provided for @rentTenantQuestion.
  ///
  /// In ar, this message translates to:
  /// **'مستأجر؟'**
  String get rentTenantQuestion;

  /// No description provided for @rentTenantPitch.
  ///
  /// In ar, this message translates to:
  /// **'لا تفوّت موعداً، واحتفظ بإيصال لكل شهر. الدفعات تدخل كمصروف.'**
  String get rentTenantPitch;

  /// No description provided for @rentThisMonthLandlord.
  ///
  /// In ar, this message translates to:
  /// **'إيجارات هذا الشهر'**
  String get rentThisMonthLandlord;

  /// No description provided for @rentThisMonthTenant.
  ///
  /// In ar, this message translates to:
  /// **'إيجارك هذا الشهر'**
  String get rentThisMonthTenant;

  /// No description provided for @rentCountProperties.
  ///
  /// In ar, this message translates to:
  /// **'عقارات'**
  String get rentCountProperties;

  /// No description provided for @rentCountContracts.
  ///
  /// In ar, this message translates to:
  /// **'عقود'**
  String get rentCountContracts;

  /// No description provided for @rentCountTenants.
  ///
  /// In ar, this message translates to:
  /// **'مستأجرين'**
  String get rentCountTenants;

  /// No description provided for @rentPaidTile.
  ///
  /// In ar, this message translates to:
  /// **'المدفوع'**
  String get rentPaidTile;

  /// No description provided for @rentDueTile.
  ///
  /// In ar, this message translates to:
  /// **'المستحق'**
  String get rentDueTile;

  /// No description provided for @rentLateTile.
  ///
  /// In ar, this message translates to:
  /// **'المتأخر'**
  String get rentLateTile;

  /// No description provided for @rentSearchHint.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالمستأجر أو العقار'**
  String get rentSearchHint;

  /// No description provided for @rentFilterAll.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get rentFilterAll;

  /// No description provided for @rentFilterPaid.
  ///
  /// In ar, this message translates to:
  /// **'مدفوع'**
  String get rentFilterPaid;

  /// No description provided for @rentFilterDue.
  ///
  /// In ar, this message translates to:
  /// **'مستحق'**
  String get rentFilterDue;

  /// No description provided for @rentFilterLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get rentFilterLate;

  /// No description provided for @rentFilterUpcoming.
  ///
  /// In ar, this message translates to:
  /// **'قادم'**
  String get rentFilterUpcoming;

  /// No description provided for @rentNoMatches.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد عقود مطابقة'**
  String get rentNoMatches;

  /// No description provided for @rentDueDayShort.
  ///
  /// In ar, this message translates to:
  /// **'يوم {day}'**
  String rentDueDayShort(String day);

  /// No description provided for @rentRoleTenant.
  ///
  /// In ar, this message translates to:
  /// **'مستأجر'**
  String get rentRoleTenant;

  /// No description provided for @rentEnded.
  ///
  /// In ar, this message translates to:
  /// **'منتهٍ'**
  String get rentEnded;

  /// No description provided for @rentWhoAreYou.
  ///
  /// In ar, this message translates to:
  /// **'من أنت في هذا العقد؟'**
  String get rentWhoAreYou;

  /// No description provided for @rentIAmLandlord.
  ///
  /// In ar, this message translates to:
  /// **'أنا مؤجّر'**
  String get rentIAmLandlord;

  /// No description provided for @rentIAmLandlordHint.
  ///
  /// In ar, this message translates to:
  /// **'أستلم الإيجار — يُسجَّل كدخل'**
  String get rentIAmLandlordHint;

  /// No description provided for @rentIAmTenant.
  ///
  /// In ar, this message translates to:
  /// **'أنا مستأجر'**
  String get rentIAmTenant;

  /// No description provided for @rentIAmTenantHint.
  ///
  /// In ar, this message translates to:
  /// **'أدفع الإيجار — يُسجَّل كمصروف'**
  String get rentIAmTenantHint;

  /// No description provided for @rentContinue.
  ///
  /// In ar, this message translates to:
  /// **'متابعة'**
  String get rentContinue;

  /// No description provided for @rentTheTenant.
  ///
  /// In ar, this message translates to:
  /// **'المستأجر'**
  String get rentTheTenant;

  /// No description provided for @rentTheLandlord.
  ///
  /// In ar, this message translates to:
  /// **'المؤجّر'**
  String get rentTheLandlord;

  /// No description provided for @rentEditContract.
  ///
  /// In ar, this message translates to:
  /// **'تعديل العقد'**
  String get rentEditContract;

  /// No description provided for @rentStepOf.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {step} من {total}'**
  String rentStepOf(String step, String total);

  /// No description provided for @rentNextContractDetails.
  ///
  /// In ar, this message translates to:
  /// **'التالي: تفاصيل العقد'**
  String get rentNextContractDetails;

  /// No description provided for @rentSaveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get rentSaveChanges;

  /// No description provided for @rentSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ الإيجار'**
  String get rentSave;

  /// No description provided for @rentPropertyAndTenant.
  ///
  /// In ar, this message translates to:
  /// **'العقار والمستأجر'**
  String get rentPropertyAndTenant;

  /// No description provided for @rentPropertyAndLandlord.
  ///
  /// In ar, this message translates to:
  /// **'العقار والمؤجّر'**
  String get rentPropertyAndLandlord;

  /// No description provided for @rentPropertyName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العقار'**
  String get rentPropertyName;

  /// No description provided for @rentPropertyNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: شقة عبدون'**
  String get rentPropertyNameHint;

  /// No description provided for @rentPropertyType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get rentPropertyType;

  /// No description provided for @rentAddress.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get rentAddress;

  /// No description provided for @rentAddressHint.
  ///
  /// In ar, this message translates to:
  /// **'الحي، الشارع'**
  String get rentAddressHint;

  /// No description provided for @rentUnit.
  ///
  /// In ar, this message translates to:
  /// **'الوحدة'**
  String get rentUnit;

  /// No description provided for @rentUnitHint.
  ///
  /// In ar, this message translates to:
  /// **'4ب'**
  String get rentUnitHint;

  /// No description provided for @rentPropertyPhoto.
  ///
  /// In ar, this message translates to:
  /// **'صورة العقار'**
  String get rentPropertyPhoto;

  /// No description provided for @rentAdded.
  ///
  /// In ar, this message translates to:
  /// **'تمت الإضافة'**
  String get rentAdded;

  /// No description provided for @rentFromContacts.
  ///
  /// In ar, this message translates to:
  /// **'من جهات الاتصال'**
  String get rentFromContacts;

  /// No description provided for @rentName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get rentName;

  /// No description provided for @rentTenantNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستأجر'**
  String get rentTenantNameHint;

  /// No description provided for @rentLandlordNameHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم المؤجّر'**
  String get rentLandlordNameHint;

  /// No description provided for @rentPhone.
  ///
  /// In ar, this message translates to:
  /// **'رقم الهاتف'**
  String get rentPhone;

  /// No description provided for @rentContractDetails.
  ///
  /// In ar, this message translates to:
  /// **'تفاصيل العقد'**
  String get rentContractDetails;

  /// No description provided for @rentMonthlyExpected.
  ///
  /// In ar, this message translates to:
  /// **'الإيجار الشهري المتوقّع'**
  String get rentMonthlyExpected;

  /// No description provided for @rentMonthly.
  ///
  /// In ar, this message translates to:
  /// **'الإيجار الشهري'**
  String get rentMonthly;

  /// No description provided for @rentStartDate.
  ///
  /// In ar, this message translates to:
  /// **'بداية العقد'**
  String get rentStartDate;

  /// No description provided for @rentEndDate.
  ///
  /// In ar, this message translates to:
  /// **'نهاية العقد'**
  String get rentEndDate;

  /// No description provided for @rentDueDate.
  ///
  /// In ar, this message translates to:
  /// **'موعد الدفع'**
  String get rentDueDate;

  /// No description provided for @rentDueDayOfMonth.
  ///
  /// In ar, this message translates to:
  /// **'يوم {day} من الشهر'**
  String rentDueDayOfMonth(String day);

  /// No description provided for @rentDeposit.
  ///
  /// In ar, this message translates to:
  /// **'التأمين'**
  String get rentDeposit;

  /// No description provided for @rentAmountType.
  ///
  /// In ar, this message translates to:
  /// **'قيمة الإيجار'**
  String get rentAmountType;

  /// No description provided for @rentVariable.
  ///
  /// In ar, this message translates to:
  /// **'متغيّرة'**
  String get rentVariable;

  /// No description provided for @rentFixed.
  ///
  /// In ar, this message translates to:
  /// **'ثابتة'**
  String get rentFixed;

  /// No description provided for @rentAttachContract.
  ///
  /// In ar, this message translates to:
  /// **'إرفاق العقد'**
  String get rentAttachContract;

  /// No description provided for @rentImageOrPdf.
  ///
  /// In ar, this message translates to:
  /// **'صورة أو PDF'**
  String get rentImageOrPdf;

  /// No description provided for @rentScheduleWillCreate.
  ///
  /// In ar, this message translates to:
  /// **'سننشئ '**
  String get rentScheduleWillCreate;

  /// No description provided for @rentScheduleWillBecome.
  ///
  /// In ar, this message translates to:
  /// **'سيصبح الجدول '**
  String get rentScheduleWillBecome;

  /// No description provided for @rentScheduleAmount.
  ///
  /// In ar, this message translates to:
  /// **' بقيمة {amount}'**
  String rentScheduleAmount(String amount);

  /// No description provided for @rentScheduleRange.
  ///
  /// In ar, this message translates to:
  /// **'، من {from} حتى {to}.'**
  String rentScheduleRange(String from, String to);

  /// No description provided for @rentScheduleVariableHint.
  ///
  /// In ar, this message translates to:
  /// **' يمكنك تعديل المبلغ عند تسجيل كل دفعة.'**
  String get rentScheduleVariableHint;

  /// No description provided for @rentPhoneContacts.
  ///
  /// In ar, this message translates to:
  /// **'جهات اتصال الهاتف'**
  String get rentPhoneContacts;

  /// No description provided for @rentFromPeople.
  ///
  /// In ar, this message translates to:
  /// **'من «الناس» في ذمّة'**
  String get rentFromPeople;

  /// No description provided for @rentContactsFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح جهات الاتصال'**
  String get rentContactsFailed;

  /// No description provided for @rentNoPeopleYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أشخاص في قائمة «الناس» بعد'**
  String get rentNoPeopleYet;

  /// No description provided for @rentEnterPropertyName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم العقار'**
  String get rentEnterPropertyName;

  /// No description provided for @rentEnterMonthly.
  ///
  /// In ar, this message translates to:
  /// **'أدخل قيمة الإيجار الشهري'**
  String get rentEnterMonthly;

  /// No description provided for @rentNotFound.
  ///
  /// In ar, this message translates to:
  /// **'العقد غير موجود'**
  String get rentNotFound;

  /// No description provided for @rentSharing.
  ///
  /// In ar, this message translates to:
  /// **'المشاركة'**
  String get rentSharing;

  /// No description provided for @rentShareWithTenant.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة مع المستأجر'**
  String get rentShareWithTenant;

  /// No description provided for @rentReminders.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get rentReminders;

  /// No description provided for @rentProposeRenewal.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح تجديد'**
  String get rentProposeRenewal;

  /// No description provided for @rentDepositSettlement.
  ///
  /// In ar, this message translates to:
  /// **'تسوية التأمين'**
  String get rentDepositSettlement;

  /// No description provided for @rentEndContract.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء العقد'**
  String get rentEndContract;

  /// No description provided for @rentDeleteContract.
  ///
  /// In ar, this message translates to:
  /// **'حذف العقد'**
  String get rentDeleteContract;

  /// No description provided for @rentEndedSettled.
  ///
  /// In ar, this message translates to:
  /// **'انتهى العقد وتمّت تسوية التأمين.'**
  String get rentEndedSettled;

  /// No description provided for @rentEndedNote.
  ///
  /// In ar, this message translates to:
  /// **'انتهى هذا العقد.'**
  String get rentEndedNote;

  /// No description provided for @rentRecordPayment.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة'**
  String get rentRecordPayment;

  /// No description provided for @rentIPaid.
  ///
  /// In ar, this message translates to:
  /// **'دفعت الإيجار'**
  String get rentIPaid;

  /// No description provided for @rentTenantExpenseNote.
  ///
  /// In ar, this message translates to:
  /// **'كل دفعة تُسجَّل كمصروف في فئة «{category}».'**
  String rentTenantExpenseNote(String category);

  /// No description provided for @rentPayments.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات'**
  String get rentPayments;

  /// No description provided for @rentPaidOf.
  ///
  /// In ar, this message translates to:
  /// **'{paid} من {total} مدفوعة'**
  String rentPaidOf(String paid, String total);

  /// No description provided for @rentSharedActivity.
  ///
  /// In ar, this message translates to:
  /// **'النشاط المشترك'**
  String get rentSharedActivity;

  /// No description provided for @rentVisibleToBoth.
  ///
  /// In ar, this message translates to:
  /// **'يراه الطرفان'**
  String get rentVisibleToBoth;

  /// No description provided for @rentTenantLabel.
  ///
  /// In ar, this message translates to:
  /// **'المستأجر: {name}'**
  String rentTenantLabel(String name);

  /// No description provided for @rentUnitLabel.
  ///
  /// In ar, this message translates to:
  /// **'وحدة {unit}'**
  String rentUnitLabel(String unit);

  /// No description provided for @rentLandlordLabel.
  ///
  /// In ar, this message translates to:
  /// **'المؤجّر: {name}'**
  String rentLandlordLabel(String name);

  /// No description provided for @rentLinkedWith.
  ///
  /// In ar, this message translates to:
  /// **'مرتبط مع {name}'**
  String rentLinkedWith(String name);

  /// No description provided for @rentNextPayment.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة القادمة'**
  String get rentNextPayment;

  /// No description provided for @rentYourNextRent.
  ///
  /// In ar, this message translates to:
  /// **'إيجارك القادم'**
  String get rentYourNextRent;

  /// No description provided for @rentDuration.
  ///
  /// In ar, this message translates to:
  /// **'المدة'**
  String get rentDuration;

  /// No description provided for @rentEnds.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي'**
  String get rentEnds;

  /// No description provided for @rentPaidInYear.
  ///
  /// In ar, this message translates to:
  /// **'دفعت في {year}'**
  String rentPaidInYear(String year);

  /// No description provided for @rentContractEnds.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي العقد'**
  String get rentContractEnds;

  /// No description provided for @rentShowLess.
  ///
  /// In ar, this message translates to:
  /// **'عرض أقل'**
  String get rentShowLess;

  /// No description provided for @rentShowFullHistory.
  ///
  /// In ar, this message translates to:
  /// **'عرض السجل الكامل'**
  String get rentShowFullHistory;

  /// No description provided for @rentFlaggedBy.
  ///
  /// In ar, this message translates to:
  /// **'طلب {name} تصحيح المعلومات'**
  String rentFlaggedBy(String name);

  /// No description provided for @rentInviteExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت صلاحية الدعوة'**
  String get rentInviteExpired;

  /// No description provided for @rentAwaitingAcceptance.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار قبول الدعوة'**
  String get rentAwaitingAcceptance;

  /// No description provided for @rentSendNewInviteHint.
  ///
  /// In ar, this message translates to:
  /// **'أرسل دعوة جديدة ليربط المستأجر العقد.'**
  String get rentSendNewInviteHint;

  /// No description provided for @rentInviteCodeLabel.
  ///
  /// In ar, this message translates to:
  /// **'رمز الدعوة: {code}'**
  String rentInviteCodeLabel(String code);

  /// No description provided for @rentSendNewInvite.
  ///
  /// In ar, this message translates to:
  /// **'إرسال دعوة جديدة'**
  String get rentSendNewInvite;

  /// No description provided for @rentResend.
  ///
  /// In ar, this message translates to:
  /// **'إعادة الإرسال'**
  String get rentResend;

  /// No description provided for @rentReference.
  ///
  /// In ar, this message translates to:
  /// **'مرجع {ref}'**
  String rentReference(String ref);

  /// No description provided for @rentAwaitingYourConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار تأكيدك'**
  String get rentAwaitingYourConfirmation;

  /// No description provided for @rentProofAttached.
  ///
  /// In ar, this message translates to:
  /// **'إثبات التحويل مرفق'**
  String get rentProofAttached;

  /// No description provided for @rentView.
  ///
  /// In ar, this message translates to:
  /// **'عرض'**
  String get rentView;

  /// No description provided for @rentConfirmReceipt.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الاستلام'**
  String get rentConfirmReceipt;

  /// No description provided for @rentNotReceived.
  ///
  /// In ar, this message translates to:
  /// **'لم يصلني'**
  String get rentNotReceived;

  /// No description provided for @rentRenewalOfferFrom.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح تجديد من {name}'**
  String rentRenewalOfferFrom(String name);

  /// No description provided for @rentDepositReady.
  ///
  /// In ar, this message translates to:
  /// **'تسوية التأمين جاهزة'**
  String get rentDepositReady;

  /// No description provided for @rentPerMonth.
  ///
  /// In ar, this message translates to:
  /// **'{amount} شهرياً'**
  String rentPerMonth(String amount);

  /// No description provided for @rentReviewDeductions.
  ///
  /// In ar, this message translates to:
  /// **'راجع الخصومات ووافق أو اعترض'**
  String get rentReviewDeductions;

  /// No description provided for @rentYou.
  ///
  /// In ar, this message translates to:
  /// **'أنت'**
  String get rentYou;

  /// No description provided for @rentActLinked.
  ///
  /// In ar, this message translates to:
  /// **'{name} قبل الدعوة وربط العقد'**
  String rentActLinked(String name);

  /// No description provided for @rentActProofSent.
  ///
  /// In ar, this message translates to:
  /// **'{name} أرسل إثبات دفع {month}'**
  String rentActProofSent(String month, String name);

  /// No description provided for @rentActReported.
  ///
  /// In ar, this message translates to:
  /// **'{name} أبلغ بدفع {month}'**
  String rentActReported(String month, String name);

  /// No description provided for @rentActReceiptSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل إيصال {month} تلقائياً'**
  String rentActReceiptSent(String month);

  /// No description provided for @rentActConfirmed.
  ///
  /// In ar, this message translates to:
  /// **'{name} أكّد دفعة {month}'**
  String rentActConfirmed(String month, String name);

  /// No description provided for @rentActRejected.
  ///
  /// In ar, this message translates to:
  /// **'{name}: لم تصل دفعة {month}'**
  String rentActRejected(String month, String name);

  /// No description provided for @rentActMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'{name} أرسل طلب صيانة'**
  String rentActMaintenance(String name);

  /// No description provided for @rentActPostpone.
  ///
  /// In ar, this message translates to:
  /// **'{name} طلب تأجيل دفعة {month}'**
  String rentActPostpone(String month, String name);

  /// No description provided for @rentActRenewal.
  ///
  /// In ar, this message translates to:
  /// **'{name} اقترح تجديد العقد'**
  String rentActRenewal(String name);

  /// No description provided for @rentActDeposit.
  ///
  /// In ar, this message translates to:
  /// **'{name} أرسل تسوية التأمين'**
  String rentActDeposit(String name);

  /// No description provided for @rentActOther.
  ///
  /// In ar, this message translates to:
  /// **'{name} أرسل طلباً'**
  String rentActOther(String name);

  /// No description provided for @rentOutRenewalAccepted.
  ///
  /// In ar, this message translates to:
  /// **'قُبل التجديد'**
  String get rentOutRenewalAccepted;

  /// No description provided for @rentOutDepositSettled.
  ///
  /// In ar, this message translates to:
  /// **'تمّت تسوية التأمين'**
  String get rentOutDepositSettled;

  /// No description provided for @rentOutAccepted.
  ///
  /// In ar, this message translates to:
  /// **'قُبل الطلب'**
  String get rentOutAccepted;

  /// No description provided for @rentOutRejected.
  ///
  /// In ar, this message translates to:
  /// **'رُفض الطلب'**
  String get rentOutRejected;

  /// No description provided for @rentOutDone.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل طلب الصيانة'**
  String get rentOutDone;

  /// No description provided for @rentOutUpdated.
  ///
  /// In ar, this message translates to:
  /// **'تحدّث الطلب'**
  String get rentOutUpdated;

  /// No description provided for @rentNoActivity.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد نشاط بعد.'**
  String get rentNoActivity;

  /// No description provided for @rentOpenRequests.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات المفتوحة'**
  String get rentOpenRequests;

  /// No description provided for @rentRequests.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات'**
  String get rentRequests;

  /// No description provided for @rentContractFile.
  ///
  /// In ar, this message translates to:
  /// **'ملف العقد'**
  String get rentContractFile;

  /// No description provided for @rentContractShareText.
  ///
  /// In ar, this message translates to:
  /// **'عقد {property}'**
  String rentContractShareText(String property);

  /// No description provided for @rentOpen.
  ///
  /// In ar, this message translates to:
  /// **'فتح'**
  String get rentOpen;

  /// No description provided for @rentRevertTitle.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء تسجيل الدفعة؟'**
  String get rentRevertTitle;

  /// No description provided for @rentRevertBody.
  ///
  /// In ar, this message translates to:
  /// **'ستُحذف حركة {month} من «المال» أيضاً.'**
  String rentRevertBody(String month);

  /// No description provided for @rentCancel.
  ///
  /// In ar, this message translates to:
  /// **'تراجع'**
  String get rentCancel;

  /// No description provided for @rentRevertAction.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء التسجيل'**
  String get rentRevertAction;

  /// No description provided for @rentDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف العقد؟'**
  String get rentDeleteTitle;

  /// No description provided for @rentDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'تبقى الدفعات المسجّلة في «المال» كما هي، ويُحذف العقد وجدوله فقط.'**
  String get rentDeleteBody;

  /// No description provided for @rentDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get rentDelete;

  /// No description provided for @rentJustNow.
  ///
  /// In ar, this message translates to:
  /// **'الآن'**
  String get rentJustNow;

  /// No description provided for @rentMinutesAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبل دقيقة} =2{قبل دقيقتين} few{قبل {count} دقائق} other{قبل {count} دقيقة}}'**
  String rentMinutesAgo(num count);

  /// No description provided for @rentHoursAgo.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قبل ساعة} =2{قبل ساعتين} few{قبل {count} ساعات} other{قبل {count} ساعة}}'**
  String rentHoursAgo(num count);

  /// No description provided for @rentTodayAt.
  ///
  /// In ar, this message translates to:
  /// **'اليوم · {time}'**
  String rentTodayAt(String time);

  /// No description provided for @rentImageLoadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر تحميل الصورة'**
  String get rentImageLoadFailed;

  /// No description provided for @rentReportSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل الإبلاغ إلى {name}'**
  String rentReportSent(String name);

  /// No description provided for @rentRecordRentPayment.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعة إيجار'**
  String get rentRecordRentPayment;

  /// No description provided for @rentAmountReceived.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المستلم'**
  String get rentAmountReceived;

  /// No description provided for @rentAmountPaid.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ المدفوع'**
  String get rentAmountPaid;

  /// No description provided for @rentPaymentDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الدفع'**
  String get rentPaymentDate;

  /// No description provided for @rentTodayDate.
  ///
  /// In ar, this message translates to:
  /// **'اليوم، {date}'**
  String rentTodayDate(String date);

  /// No description provided for @rentPaymentMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة الدفع'**
  String get rentPaymentMethod;

  /// No description provided for @rentReferenceNumber.
  ///
  /// In ar, this message translates to:
  /// **'رقم المرجع'**
  String get rentReferenceNumber;

  /// No description provided for @rentReferenceHint.
  ///
  /// In ar, this message translates to:
  /// **'رقم الحوالة أو الشيك'**
  String get rentReferenceHint;

  /// No description provided for @rentGoesToIncome.
  ///
  /// In ar, this message translates to:
  /// **'تُسجَّل كدخل في «المال»'**
  String get rentGoesToIncome;

  /// No description provided for @rentGoesToExpense.
  ///
  /// In ar, this message translates to:
  /// **'تُسجَّل كمصروف في «المال»'**
  String get rentGoesToExpense;

  /// No description provided for @rentAddAccountFirst.
  ///
  /// In ar, this message translates to:
  /// **'أضف حساباً في «المال» أولاً'**
  String get rentAddAccountFirst;

  /// No description provided for @rentAccountCategory.
  ///
  /// In ar, this message translates to:
  /// **'الحساب: {account} · الفئة: {category}'**
  String rentAccountCategory(String account, String category);

  /// No description provided for @rentConfirmPayment.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الدفع'**
  String get rentConfirmPayment;

  /// No description provided for @rentEnterValidAmount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً صحيحاً'**
  String get rentEnterValidAmount;

  /// No description provided for @rentReportTo.
  ///
  /// In ar, this message translates to:
  /// **'إبلاغ {name} بالدفع'**
  String rentReportTo(String name);

  /// No description provided for @rentPaymentProof.
  ///
  /// In ar, this message translates to:
  /// **'إثبات الدفع'**
  String get rentPaymentProof;

  /// No description provided for @rentTransferScreenshot.
  ///
  /// In ar, this message translates to:
  /// **'لقطة التحويل'**
  String get rentTransferScreenshot;

  /// No description provided for @rentAttachScreenshot.
  ///
  /// In ar, this message translates to:
  /// **'أرفق لقطة التحويل'**
  String get rentAttachScreenshot;

  /// No description provided for @rentReportNote.
  ///
  /// In ar, this message translates to:
  /// **'يُسجَّل كمصروف عندك الآن، ويُعلَّم «مؤكّد» بعد موافقة {name}.'**
  String rentReportNote(String name);

  /// No description provided for @rentSendTo.
  ///
  /// In ar, this message translates to:
  /// **'إرسال لـ{name}'**
  String rentSendTo(String name);

  /// No description provided for @rentStepReport.
  ///
  /// In ar, this message translates to:
  /// **'تُبلغ'**
  String get rentStepReport;

  /// No description provided for @rentStepConfirms.
  ///
  /// In ar, this message translates to:
  /// **'يؤكّد {name}'**
  String rentStepConfirms(String name);

  /// No description provided for @rentStepReceipt.
  ///
  /// In ar, this message translates to:
  /// **'يصلك الإيصال'**
  String get rentStepReceipt;

  /// No description provided for @rentTakePhoto.
  ///
  /// In ar, this message translates to:
  /// **'التقاط صورة'**
  String get rentTakePhoto;

  /// No description provided for @rentFromGallery.
  ///
  /// In ar, this message translates to:
  /// **'من المعرض'**
  String get rentFromGallery;

  /// No description provided for @rentShareNeedsLogin.
  ///
  /// In ar, this message translates to:
  /// **'المشاركة تتطلّب تسجيل الدخول لدى الطرفين'**
  String get rentShareNeedsLogin;

  /// No description provided for @rentWhatTheyWillSee.
  ///
  /// In ar, this message translates to:
  /// **'ما سيراه {name}'**
  String rentWhatTheyWillSee(String name);

  /// No description provided for @rentSeeTermsStatus.
  ///
  /// In ar, this message translates to:
  /// **'القيمة والمواعيد وحالة الدفعات'**
  String get rentSeeTermsStatus;

  /// No description provided for @rentEssential.
  ///
  /// In ar, this message translates to:
  /// **'أساسي'**
  String get rentEssential;

  /// No description provided for @rentReceipts.
  ///
  /// In ar, this message translates to:
  /// **'الإيصالات'**
  String get rentReceipts;

  /// No description provided for @rentNoFileYet.
  ///
  /// In ar, this message translates to:
  /// **'لم يُرفق ملف بعد'**
  String get rentNoFileYet;

  /// No description provided for @rentPrivateNotes.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظاتك الخاصة'**
  String get rentPrivateNotes;

  /// No description provided for @rentStaysWithYou.
  ///
  /// In ar, this message translates to:
  /// **'تبقى عندك فقط'**
  String get rentStaysWithYou;

  /// No description provided for @rentSendInviteVia.
  ///
  /// In ar, this message translates to:
  /// **'أرسل الدعوة عبر'**
  String get rentSendInviteVia;

  /// No description provided for @rentWhatsApp.
  ///
  /// In ar, this message translates to:
  /// **'واتساب'**
  String get rentWhatsApp;

  /// No description provided for @rentMessage.
  ///
  /// In ar, this message translates to:
  /// **'رسالة'**
  String get rentMessage;

  /// No description provided for @rentQrCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز QR'**
  String get rentQrCode;

  /// No description provided for @rentCodeCreatedOnSend.
  ///
  /// In ar, this message translates to:
  /// **'يُنشأ الرمز عند الإرسال'**
  String get rentCodeCreatedOnSend;

  /// No description provided for @rentCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get rentCopy;

  /// No description provided for @rentSharePrivacyNote.
  ///
  /// In ar, this message translates to:
  /// **'لن يرى {name} حساباتك ولا عقاراتك الأخرى. الرمز صالح 7 أيام، ويحتاج {name} تسجيل الدخول في ذمّة.'**
  String rentSharePrivacyNote(String name);

  /// No description provided for @rentSendInvite.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الدعوة'**
  String get rentSendInvite;

  /// No description provided for @rentInviteMessage.
  ///
  /// In ar, this message translates to:
  /// **'أدعوك لربط عقد إيجار «{property}» ({amount} شهرياً) في تطبيق ذمّة.\nافتح ذمّة ← المال ← الإيجارات ← «لديّ رمز دعوة» وأدخل الرمز:\n{code}\nالرمز صالح 7 أيام.'**
  String rentInviteMessage(String amount, String code, String property);

  /// No description provided for @rentInviteSubject.
  ///
  /// In ar, this message translates to:
  /// **'دعوة لربط عقد إيجار'**
  String get rentInviteSubject;

  /// No description provided for @rentScanToLink.
  ///
  /// In ar, this message translates to:
  /// **'امسح للربط'**
  String get rentScanToLink;

  /// No description provided for @rentScanHint.
  ///
  /// In ar, this message translates to:
  /// **'يمسحه {name} بكاميرا هاتفه فيفتح ذمّة على الدعوة مباشرة.'**
  String rentScanHint(String name);

  /// No description provided for @rentDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّ'**
  String get rentDone;

  /// No description provided for @rentCodeCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ رمز الدعوة'**
  String get rentCodeCopied;

  /// No description provided for @rentReceiptNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الإيصال غير موجود'**
  String get rentReceiptNotFound;

  /// No description provided for @rentAwaitingLandlordConfirmation.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار تأكيد المؤجّر'**
  String get rentAwaitingLandlordConfirmation;

  /// No description provided for @rentPaidDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّ الدفع'**
  String get rentPaidDone;

  /// No description provided for @rentReceiptFor.
  ///
  /// In ar, this message translates to:
  /// **'إيصال {month}'**
  String rentReceiptFor(String month);

  /// No description provided for @rentAddedAsIncome.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف كدخل في «المال» · {category}'**
  String rentAddedAsIncome(String category);

  /// No description provided for @rentAddedAsExpense.
  ///
  /// In ar, this message translates to:
  /// **'أُضيف كمصروف في «المال» · {category}'**
  String rentAddedAsExpense(String category);

  /// No description provided for @rentReceiptTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيصال استلام إيجار'**
  String get rentReceiptTitle;

  /// No description provided for @rentBrand.
  ///
  /// In ar, this message translates to:
  /// **'ذمّة'**
  String get rentBrand;

  /// No description provided for @rentAmountLabel.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get rentAmountLabel;

  /// No description provided for @rentSavePdf.
  ///
  /// In ar, this message translates to:
  /// **'حفظ PDF'**
  String get rentSavePdf;

  /// No description provided for @rentShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get rentShare;

  /// No description provided for @rentRowProperty.
  ///
  /// In ar, this message translates to:
  /// **'العقار'**
  String get rentRowProperty;

  /// No description provided for @rentRowPeriod.
  ///
  /// In ar, this message translates to:
  /// **'الفترة'**
  String get rentRowPeriod;

  /// No description provided for @rentRowMethod.
  ///
  /// In ar, this message translates to:
  /// **'الطريقة'**
  String get rentRowMethod;

  /// No description provided for @rentRowReference.
  ///
  /// In ar, this message translates to:
  /// **'المرجع'**
  String get rentRowReference;

  /// No description provided for @rentBeforeDue.
  ///
  /// In ar, this message translates to:
  /// **'قبل موعد الإيجار'**
  String get rentBeforeDue;

  /// No description provided for @rentRemindMeBefore.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني قبل'**
  String get rentRemindMeBefore;

  /// No description provided for @rentBefore.
  ///
  /// In ar, this message translates to:
  /// **'قبل'**
  String get rentBefore;

  /// No description provided for @rentDaysBeforeWord.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم} =2{يومين} few{أيام} other{يوماً}}'**
  String rentDaysBeforeWord(num count);

  /// No description provided for @rentOnDueDay.
  ///
  /// In ar, this message translates to:
  /// **'يوم الاستحقاق'**
  String get rentOnDueDay;

  /// No description provided for @rentWhenLate.
  ///
  /// In ar, this message translates to:
  /// **'عند التأخّر'**
  String get rentWhenLate;

  /// No description provided for @rentLateSchedule.
  ///
  /// In ar, this message translates to:
  /// **'بعد يوم من الموعد، ثم كل 3 أيام حتى يُسجَّل الدفع.'**
  String get rentLateSchedule;

  /// No description provided for @rentBeforeExpiry.
  ///
  /// In ar, this message translates to:
  /// **'قبل انتهاء العقد'**
  String get rentBeforeExpiry;

  /// No description provided for @rentPreview.
  ///
  /// In ar, this message translates to:
  /// **'معاينة'**
  String get rentPreview;

  /// No description provided for @rentBrandInitial.
  ///
  /// In ar, this message translates to:
  /// **'ذ'**
  String get rentBrandInitial;

  /// No description provided for @rentReminderPreview.
  ///
  /// In ar, this message translates to:
  /// **'إيجار {property} ({amount}) يستحق {when}.'**
  String rentReminderPreview(String amount, String property, String when);

  /// No description provided for @rentStatsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إحصائيات الإيجار'**
  String get rentStatsTitle;

  /// No description provided for @rentIncomeThisYear.
  ///
  /// In ar, this message translates to:
  /// **'دخل الإيجارات هذه السنة'**
  String get rentIncomeThisYear;

  /// No description provided for @rentCollected.
  ///
  /// In ar, this message translates to:
  /// **'محصّل'**
  String get rentCollected;

  /// No description provided for @rentMonthlyAverage.
  ///
  /// In ar, this message translates to:
  /// **'متوسط شهري'**
  String get rentMonthlyAverage;

  /// No description provided for @rentCollectionRate.
  ///
  /// In ar, this message translates to:
  /// **'نسبة التحصيل'**
  String get rentCollectionRate;

  /// No description provided for @rentSummary.
  ///
  /// In ar, this message translates to:
  /// **'الملخّص'**
  String get rentSummary;

  /// No description provided for @rentIncomeAsLandlord.
  ///
  /// In ar, this message translates to:
  /// **'دخل الإيجارات (كمؤجّر)'**
  String get rentIncomeAsLandlord;

  /// No description provided for @rentExpenseAsTenant.
  ///
  /// In ar, this message translates to:
  /// **'مصاريف الإيجار (كمستأجر)'**
  String get rentExpenseAsTenant;

  /// No description provided for @rentCurrentlyLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر حالياً'**
  String get rentCurrentlyLate;

  /// No description provided for @rentNet.
  ///
  /// In ar, this message translates to:
  /// **'صافي الإيجارات'**
  String get rentNet;

  /// No description provided for @rentInviteNeedsLogin.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول وفعّل المزامنة السحابية لقبول دعوة إيجار.'**
  String get rentInviteNeedsLogin;

  /// No description provided for @rentEnterInviteCode.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز الدعوة'**
  String get rentEnterInviteCode;

  /// No description provided for @rentInviteCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'الرمز يصلك من المؤجّر عبر رسالة أو واتساب — 6 أحرف وأرقام.'**
  String get rentInviteCodeHint;

  /// No description provided for @rentViewInvite.
  ///
  /// In ar, this message translates to:
  /// **'عرض الدعوة'**
  String get rentViewInvite;

  /// No description provided for @rentInvitesYou.
  ///
  /// In ar, this message translates to:
  /// **'يدعوك لربط عقد إيجار'**
  String get rentInvitesYou;

  /// No description provided for @rentPerMonthSuffix.
  ///
  /// In ar, this message translates to:
  /// **'{currency} / شهرياً'**
  String rentPerMonthSuffix(String currency);

  /// No description provided for @rentContractTerm.
  ///
  /// In ar, this message translates to:
  /// **'مدة العقد'**
  String get rentContractTerm;

  /// No description provided for @rentOnAccept.
  ///
  /// In ar, this message translates to:
  /// **'عند القبول'**
  String get rentOnAccept;

  /// No description provided for @rentPromiseExpense.
  ///
  /// In ar, this message translates to:
  /// **'تظهر الدفعات عندك كمصروف في فئة «{category}».'**
  String rentPromiseExpense(String category);

  /// No description provided for @rentPromiseReminders.
  ///
  /// In ar, this message translates to:
  /// **'تذكير قبل كل موعد، وإيصال بعد كل دفعة يؤكّدها {name}.'**
  String rentPromiseReminders(String name);

  /// No description provided for @rentPromisePrivacy.
  ///
  /// In ar, this message translates to:
  /// **'لا يرى {name} أي شيء من حساباتك أو مصاريفك.'**
  String rentPromisePrivacy(String name);

  /// No description provided for @rentSentOn.
  ///
  /// In ar, this message translates to:
  /// **'أُرسلت {date}'**
  String rentSentOn(String date);

  /// No description provided for @rentExpires.
  ///
  /// In ar, this message translates to:
  /// **'تنتهي {when}'**
  String rentExpires(String when);

  /// No description provided for @rentAcceptAndLink.
  ///
  /// In ar, this message translates to:
  /// **'قبول وربط العقد'**
  String get rentAcceptAndLink;

  /// No description provided for @rentInfoWrong.
  ///
  /// In ar, this message translates to:
  /// **'المعلومات غير صحيحة'**
  String get rentInfoWrong;

  /// No description provided for @rentEnterFullCode.
  ///
  /// In ar, this message translates to:
  /// **'أدخل رمز الدعوة كاملاً'**
  String get rentEnterFullCode;

  /// No description provided for @rentInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح أو انتهت صلاحيته'**
  String get rentInvalidCode;

  /// No description provided for @rentWhatToCorrect.
  ///
  /// In ar, this message translates to:
  /// **'ما الذي يحتاج تصحيحاً؟'**
  String get rentWhatToCorrect;

  /// No description provided for @rentCorrectionHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الإيجار 240 وليس 250'**
  String get rentCorrectionHint;

  /// No description provided for @rentSendToLandlord.
  ///
  /// In ar, this message translates to:
  /// **'إرسال للمؤجّر'**
  String get rentSendToLandlord;

  /// No description provided for @rentReturnedForCorrection.
  ///
  /// In ar, this message translates to:
  /// **'أُعيدت الدعوة للمؤجّر ليصحّحها'**
  String get rentReturnedForCorrection;

  /// No description provided for @rentTag.
  ///
  /// In ar, this message translates to:
  /// **'إيجار · {month}'**
  String rentTag(String month);

  /// No description provided for @rentNotLinked.
  ///
  /// In ar, this message translates to:
  /// **'العقد غير مرتبط'**
  String get rentNotLinked;

  /// No description provided for @rentWithName.
  ///
  /// In ar, this message translates to:
  /// **'{property} · مع {name}'**
  String rentWithName(String name, String property);

  /// No description provided for @rentNewRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلب جديد'**
  String get rentNewRequest;

  /// No description provided for @rentOpenCount.
  ///
  /// In ar, this message translates to:
  /// **'مفتوحة · {n}'**
  String rentOpenCount(String n);

  /// No description provided for @rentClosed.
  ///
  /// In ar, this message translates to:
  /// **'مغلقة'**
  String get rentClosed;

  /// No description provided for @rentNoOpenRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات مفتوحة'**
  String get rentNoOpenRequests;

  /// No description provided for @rentNoClosedRequests.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد طلبات مغلقة'**
  String get rentNoClosedRequests;

  /// No description provided for @rentFromYou.
  ///
  /// In ar, this message translates to:
  /// **'منك'**
  String get rentFromYou;

  /// No description provided for @rentFromName.
  ///
  /// In ar, this message translates to:
  /// **'من {name}'**
  String rentFromName(String name);

  /// No description provided for @rentPostponeTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأجيل دفعة {month}'**
  String rentPostponeTitle(String month);

  /// No description provided for @rentPlusDays.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{+يوم} =2{+يومين} few{+{count} أيام} other{+{count} يوماً}}'**
  String rentPlusDays(num count);

  /// No description provided for @rentAccept.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get rentAccept;

  /// No description provided for @rentDecline.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get rentDecline;

  /// No description provided for @rentPostponeAcceptNote.
  ///
  /// In ar, this message translates to:
  /// **'عند القبول يتغيّر موعد الاستحقاق والتذكيرات تلقائياً.'**
  String get rentPostponeAcceptNote;

  /// No description provided for @rentRenewalLine.
  ///
  /// In ar, this message translates to:
  /// **'تجديد العقد · {amount}'**
  String rentRenewalLine(String amount);

  /// No description provided for @rentDepositLine.
  ///
  /// In ar, this message translates to:
  /// **'تسوية التأمين · خصومات {amount}'**
  String rentDepositLine(String amount);

  /// No description provided for @rentMaintenanceRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلب صيانة'**
  String get rentMaintenanceRequest;

  /// No description provided for @rentRequest.
  ///
  /// In ar, this message translates to:
  /// **'طلب'**
  String get rentRequest;

  /// No description provided for @rentKindMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'صيانة'**
  String get rentKindMaintenance;

  /// No description provided for @rentKindRenewalWish.
  ///
  /// In ar, this message translates to:
  /// **'طلب تجديد'**
  String get rentKindRenewalWish;

  /// No description provided for @rentKindOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get rentKindOther;

  /// No description provided for @rentKindPostpone.
  ///
  /// In ar, this message translates to:
  /// **'تأجيل دفعة'**
  String get rentKindPostpone;

  /// No description provided for @rentKindRenewal.
  ///
  /// In ar, this message translates to:
  /// **'تجديد العقد'**
  String get rentKindRenewal;

  /// No description provided for @rentStepSent.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل'**
  String get rentStepSent;

  /// No description provided for @rentStepInProgress.
  ///
  /// In ar, this message translates to:
  /// **'قيد المتابعة'**
  String get rentStepInProgress;

  /// No description provided for @rentSendRenewalOffer.
  ///
  /// In ar, this message translates to:
  /// **'إرسال اقتراح تجديد'**
  String get rentSendRenewalOffer;

  /// No description provided for @rentAwaitingYourReply.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار ردّك'**
  String get rentAwaitingYourReply;

  /// No description provided for @rentAwaitingReply.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار الرد'**
  String get rentAwaitingReply;

  /// No description provided for @rentCounterOffer.
  ///
  /// In ar, this message translates to:
  /// **'عرض مضاد'**
  String get rentCounterOffer;

  /// No description provided for @rentObjection.
  ///
  /// In ar, this message translates to:
  /// **'اعتراض'**
  String get rentObjection;

  /// No description provided for @rentAccepted.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get rentAccepted;

  /// No description provided for @rentDeclined.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get rentDeclined;

  /// No description provided for @rentShortReplyOptional.
  ///
  /// In ar, this message translates to:
  /// **'ردّ قصير (اختياري)'**
  String get rentShortReplyOptional;

  /// No description provided for @rentDeclineReason.
  ///
  /// In ar, this message translates to:
  /// **'سبب الرفض'**
  String get rentDeclineReason;

  /// No description provided for @rentReplyHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الفنّي قادم يوم السبت الساعة 10'**
  String get rentReplyHint;

  /// No description provided for @rentSend.
  ///
  /// In ar, this message translates to:
  /// **'إرسال'**
  String get rentSend;

  /// No description provided for @rentToName.
  ///
  /// In ar, this message translates to:
  /// **'إلى {name} · {property}'**
  String rentToName(String name, String property);

  /// No description provided for @rentNothingToPostpone.
  ///
  /// In ar, this message translates to:
  /// **'لا توجد دفعات غير مسجّلة لتأجيلها.'**
  String get rentNothingToPostpone;

  /// No description provided for @rentPaymentField.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة'**
  String get rentPaymentField;

  /// No description provided for @rentNewDate.
  ///
  /// In ar, this message translates to:
  /// **'الموعد الجديد'**
  String get rentNewDate;

  /// No description provided for @rentPickDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر التاريخ'**
  String get rentPickDate;

  /// No description provided for @rentReason.
  ///
  /// In ar, this message translates to:
  /// **'السبب'**
  String get rentReason;

  /// No description provided for @rentDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get rentDescription;

  /// No description provided for @rentHintMaintenance.
  ///
  /// In ar, this message translates to:
  /// **'مثال: تسريب ماء تحت مغسلة المطبخ منذ يومين.'**
  String get rentHintMaintenance;

  /// No description provided for @rentHintPostpone.
  ///
  /// In ar, this message translates to:
  /// **'مثال: الراتب يتأخّر هذا الشهر.'**
  String get rentHintPostpone;

  /// No description provided for @rentHintRenewal.
  ///
  /// In ar, this message translates to:
  /// **'مثال: أرغب بتجديد العقد لسنة أخرى.'**
  String get rentHintRenewal;

  /// No description provided for @rentHintOther.
  ///
  /// In ar, this message translates to:
  /// **'اكتب طلبك'**
  String get rentHintOther;

  /// No description provided for @rentPhotos.
  ///
  /// In ar, this message translates to:
  /// **'صور'**
  String get rentPhotos;

  /// No description provided for @rentPriority.
  ///
  /// In ar, this message translates to:
  /// **'الأولوية'**
  String get rentPriority;

  /// No description provided for @rentUrgent.
  ///
  /// In ar, this message translates to:
  /// **'عاجل'**
  String get rentUrgent;

  /// No description provided for @rentNormal.
  ///
  /// In ar, this message translates to:
  /// **'عادي'**
  String get rentNormal;

  /// No description provided for @rentSendRequest.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الطلب'**
  String get rentSendRequest;

  /// No description provided for @rentDescribeRequest.
  ///
  /// In ar, this message translates to:
  /// **'اكتب وصفاً للطلب'**
  String get rentDescribeRequest;

  /// No description provided for @rentPickPaymentAndDate.
  ///
  /// In ar, this message translates to:
  /// **'اختر الدفعة والموعد الجديد'**
  String get rentPickPaymentAndDate;

  /// No description provided for @rentToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get rentToday;

  /// No description provided for @rentYesterday.
  ///
  /// In ar, this message translates to:
  /// **'أمس'**
  String get rentYesterday;

  /// No description provided for @rentOfferNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الاقتراح غير موجود'**
  String get rentOfferNotFound;

  /// No description provided for @rentYourRenewalOffer.
  ///
  /// In ar, this message translates to:
  /// **'اقتراحك للتجديد'**
  String get rentYourRenewalOffer;

  /// No description provided for @rentRenewTitle.
  ///
  /// In ar, this message translates to:
  /// **'تجديد عقد {property}'**
  String rentRenewTitle(String property);

  /// No description provided for @rentCurrent.
  ///
  /// In ar, this message translates to:
  /// **'الحالي'**
  String get rentCurrent;

  /// No description provided for @rentProposed.
  ///
  /// In ar, this message translates to:
  /// **'المقترح'**
  String get rentProposed;

  /// No description provided for @rentRentRow.
  ///
  /// In ar, this message translates to:
  /// **'الإيجار'**
  String get rentRentRow;

  /// No description provided for @rentStarts.
  ///
  /// In ar, this message translates to:
  /// **'يبدأ'**
  String get rentStarts;

  /// No description provided for @rentYearlyDifference.
  ///
  /// In ar, this message translates to:
  /// **'الفرق على السنة'**
  String get rentYearlyDifference;

  /// No description provided for @rentYouProposedCounter.
  ///
  /// In ar, this message translates to:
  /// **'اقترحت {amount} — بانتظار ردّ {name}'**
  String rentYouProposedCounter(String amount, String name);

  /// No description provided for @rentTenantProposes.
  ///
  /// In ar, this message translates to:
  /// **'المستأجر يقترح {amount}'**
  String rentTenantProposes(String amount);

  /// No description provided for @rentReplyBy.
  ///
  /// In ar, this message translates to:
  /// **'يرجى الرد قبل {date}'**
  String rentReplyBy(String date);

  /// No description provided for @rentRenewalAcceptedNote.
  ///
  /// In ar, this message translates to:
  /// **'قُبل التجديد وأُنشئت الدفعات الجديدة للطرفين.'**
  String get rentRenewalAcceptedNote;

  /// No description provided for @rentOfferClosed.
  ///
  /// In ar, this message translates to:
  /// **'أُغلق هذا الاقتراح.'**
  String get rentOfferClosed;

  /// No description provided for @rentAcceptRenewal.
  ///
  /// In ar, this message translates to:
  /// **'قبول التجديد'**
  String get rentAcceptRenewal;

  /// No description provided for @rentProposeOtherAmount.
  ///
  /// In ar, this message translates to:
  /// **'اقتراح مبلغ آخر'**
  String get rentProposeOtherAmount;

  /// No description provided for @rentAcceptCreatesPayments.
  ///
  /// In ar, this message translates to:
  /// **'عند القبول ننشئ {payments} جديدة تلقائياً للطرفين.'**
  String rentAcceptCreatesPayments(String payments);

  /// No description provided for @rentAdoptAndResend.
  ///
  /// In ar, this message translates to:
  /// **'اعتماد {amount} وإعادة الإرسال'**
  String rentAdoptAndResend(String amount);

  /// No description provided for @rentWithdrawOffer.
  ///
  /// In ar, this message translates to:
  /// **'سحب الاقتراح'**
  String get rentWithdrawOffer;

  /// No description provided for @rentWithdrawnReply.
  ///
  /// In ar, this message translates to:
  /// **'سحب المؤجّر الاقتراح'**
  String get rentWithdrawnReply;

  /// No description provided for @rentRenewalIntro.
  ///
  /// In ar, this message translates to:
  /// **'العقد الحالي ينتهي {end}. التجديد يبدأ {start}.'**
  String rentRenewalIntro(String end, String start);

  /// No description provided for @rentProposedMonthly.
  ///
  /// In ar, this message translates to:
  /// **'الإيجار الشهري المقترح'**
  String get rentProposedMonthly;

  /// No description provided for @rentReplyDeadline.
  ///
  /// In ar, this message translates to:
  /// **'آخر موعد للرد'**
  String get rentReplyDeadline;

  /// No description provided for @rentMessageToTenant.
  ///
  /// In ar, this message translates to:
  /// **'رسالة للمستأجر'**
  String get rentMessageToTenant;

  /// No description provided for @rentRenewalNoteHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: زيادة بسيطة بسبب ارتفاع رسوم الخدمات.'**
  String get rentRenewalNoteHint;

  /// No description provided for @rentSendOffer.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الاقتراح'**
  String get rentSendOffer;

  /// No description provided for @rentEnterProposedRent.
  ///
  /// In ar, this message translates to:
  /// **'أدخل قيمة الإيجار المقترحة'**
  String get rentEnterProposedRent;

  /// No description provided for @rentOfferSentReply.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل اقتراح تجديد بقيمة {amount}'**
  String rentOfferSentReply(String amount);

  /// No description provided for @rentReplacedReply.
  ///
  /// In ar, this message translates to:
  /// **'استُبدل باقتراح معدّل'**
  String get rentReplacedReply;

  /// No description provided for @rentShortMessageOptional.
  ///
  /// In ar, this message translates to:
  /// **'رسالة قصيرة (اختياري)'**
  String get rentShortMessageOptional;

  /// No description provided for @rentContractEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهى العقد'**
  String get rentContractEnded;

  /// No description provided for @rentRefundToYou.
  ///
  /// In ar, this message translates to:
  /// **'المُعاد لك'**
  String get rentRefundToYou;

  /// No description provided for @rentRefundToTenant.
  ///
  /// In ar, this message translates to:
  /// **'المُعاد للمستأجر'**
  String get rentRefundToTenant;

  /// No description provided for @rentOutOfDeposit.
  ///
  /// In ar, this message translates to:
  /// **'من أصل تأمين {amount}'**
  String rentOutOfDeposit(String amount);

  /// No description provided for @rentDeductions.
  ///
  /// In ar, this message translates to:
  /// **'الخصومات'**
  String get rentDeductions;

  /// No description provided for @rentNoDeductions.
  ///
  /// In ar, this message translates to:
  /// **'لا خصومات — يُعاد التأمين كاملاً.'**
  String get rentNoDeductions;

  /// No description provided for @rentDeductionsTotal.
  ///
  /// In ar, this message translates to:
  /// **'مجموع الخصومات'**
  String get rentDeductionsTotal;

  /// No description provided for @rentAddDeduction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خصم'**
  String get rentAddDeduction;

  /// No description provided for @rentDeductionsAddedBy.
  ///
  /// In ar, this message translates to:
  /// **'أضاف {name} الخصومات · {date}'**
  String rentDeductionsAddedBy(String date, String name);

  /// No description provided for @rentObjectionTo.
  ///
  /// In ar, this message translates to:
  /// **'اعتراض على «{item}»'**
  String rentObjectionTo(String item);

  /// No description provided for @rentSettlementDone.
  ///
  /// In ar, this message translates to:
  /// **'تمّت التسوية وأُغلق العقد عند الطرفين.'**
  String get rentSettlementDone;

  /// No description provided for @rentSettlementTenantNote.
  ///
  /// In ar, this message translates to:
  /// **'بعد الموافقة يُسجَّل المبلغ كدخل عندك، ويُغلق العقد عند الطرفين.'**
  String get rentSettlementTenantNote;

  /// No description provided for @rentSettlementLandlordNote.
  ///
  /// In ar, this message translates to:
  /// **'كل خصم يحتاج دليلاً أو بنداً في العقد. بعد موافقة المستأجر يُغلق العقد عند الطرفين.'**
  String get rentSettlementLandlordNote;

  /// No description provided for @rentSendSettlement.
  ///
  /// In ar, this message translates to:
  /// **'إرسال التسوية للمستأجر'**
  String get rentSendSettlement;

  /// No description provided for @rentApproveAndReceive.
  ///
  /// In ar, this message translates to:
  /// **'موافقة واستلام {amount}'**
  String rentApproveAndReceive(String amount);

  /// No description provided for @rentObjectToItem.
  ///
  /// In ar, this message translates to:
  /// **'اعتراض على بند'**
  String get rentObjectToItem;

  /// No description provided for @rentDropAndResend.
  ///
  /// In ar, this message translates to:
  /// **'حذف البند وإعادة الإرسال'**
  String get rentDropAndResend;

  /// No description provided for @rentDepositDeduction.
  ///
  /// In ar, this message translates to:
  /// **'خصم من التأمين'**
  String get rentDepositDeduction;

  /// No description provided for @rentItem.
  ///
  /// In ar, this message translates to:
  /// **'البند'**
  String get rentItem;

  /// No description provided for @rentItemHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: إصلاح مقبض الباب'**
  String get rentItemHint;

  /// No description provided for @rentEvidence.
  ///
  /// In ar, this message translates to:
  /// **'الدليل'**
  String get rentEvidence;

  /// No description provided for @rentEvidenceHint.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة الفنّي / حسب البند 7 في العقد'**
  String get rentEvidenceHint;

  /// No description provided for @rentAddAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get rentAddAction;

  /// No description provided for @rentEnterItemAndAmount.
  ///
  /// In ar, this message translates to:
  /// **'اكتب البند والمبلغ'**
  String get rentEnterItemAndAmount;

  /// No description provided for @rentDeductionNeedsEvidence.
  ///
  /// In ar, this message translates to:
  /// **'كل خصم يحتاج دليلاً أو بنداً في العقد'**
  String get rentDeductionNeedsEvidence;

  /// No description provided for @rentSendObjection.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الاعتراض'**
  String get rentSendObjection;

  /// No description provided for @rentReplacedSettlementReply.
  ///
  /// In ar, this message translates to:
  /// **'استُبدلت بتسوية معدّلة'**
  String get rentReplacedSettlementReply;

  /// No description provided for @rentRoleLandlord.
  ///
  /// In ar, this message translates to:
  /// **'مؤجّر'**
  String get rentRoleLandlord;

  /// No description provided for @rentLinkedSince.
  ///
  /// In ar, this message translates to:
  /// **'مرتبط منذ {date}'**
  String rentLinkedSince(String date);

  /// No description provided for @rentActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get rentActive;

  /// No description provided for @rentStopped.
  ///
  /// In ar, this message translates to:
  /// **'متوقف'**
  String get rentStopped;

  /// No description provided for @rentTheySee.
  ///
  /// In ar, this message translates to:
  /// **'يراه {name}'**
  String rentTheySee(String name);

  /// No description provided for @rentTheyDontSee.
  ///
  /// In ar, this message translates to:
  /// **'لا يراه'**
  String get rentTheyDontSee;

  /// No description provided for @rentSeesPayments.
  ///
  /// In ar, this message translates to:
  /// **'الدفعات وحالاتها'**
  String get rentSeesPayments;

  /// No description provided for @rentSeesReceiptsFile.
  ///
  /// In ar, this message translates to:
  /// **'الإيصالات وملف العقد'**
  String get rentSeesReceiptsFile;

  /// No description provided for @rentSeesRequestsActivity.
  ///
  /// In ar, this message translates to:
  /// **'الطلبات والنشاط'**
  String get rentSeesRequestsActivity;

  /// No description provided for @rentSeesReports.
  ///
  /// In ar, this message translates to:
  /// **'بلاغات الدفع والإثباتات'**
  String get rentSeesReports;

  /// No description provided for @rentSeesYourRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلباتك'**
  String get rentSeesYourRequests;

  /// No description provided for @rentSeesYourResponses.
  ///
  /// In ar, this message translates to:
  /// **'قبولك أو اعتراضك'**
  String get rentSeesYourResponses;

  /// No description provided for @rentHiddenAccounts.
  ///
  /// In ar, this message translates to:
  /// **'حساباتك ورصيدك'**
  String get rentHiddenAccounts;

  /// No description provided for @rentHiddenProperties.
  ///
  /// In ar, this message translates to:
  /// **'عقاراتك الأخرى'**
  String get rentHiddenProperties;

  /// No description provided for @rentHiddenExpenses.
  ///
  /// In ar, this message translates to:
  /// **'مصاريفك الأخرى'**
  String get rentHiddenExpenses;

  /// No description provided for @rentHiddenContracts.
  ///
  /// In ar, this message translates to:
  /// **'عقودك الأخرى'**
  String get rentHiddenContracts;

  /// No description provided for @rentPermissions.
  ///
  /// In ar, this message translates to:
  /// **'الصلاحيات'**
  String get rentPermissions;

  /// No description provided for @rentCanReportPayments.
  ///
  /// In ar, this message translates to:
  /// **'يمكنه الإبلاغ عن دفعة'**
  String get rentCanReportPayments;

  /// No description provided for @rentCanSendRequests.
  ///
  /// In ar, this message translates to:
  /// **'يمكنه إرسال طلبات'**
  String get rentCanSendRequests;

  /// No description provided for @rentAutoSendReceipt.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الإيصال تلقائياً بعد التأكيد'**
  String get rentAutoSendReceipt;

  /// No description provided for @rentStopSharing.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف المشاركة'**
  String get rentStopSharing;

  /// No description provided for @rentUnlink.
  ///
  /// In ar, this message translates to:
  /// **'فك الربط'**
  String get rentUnlink;

  /// No description provided for @rentStopSharingNote.
  ///
  /// In ar, this message translates to:
  /// **'يبقى العقد عندك كما هو، ويحتفظ {name} بإيصالاته.'**
  String rentStopSharingNote(String name);

  /// No description provided for @rentUnlinkNote.
  ///
  /// In ar, this message translates to:
  /// **'تبقى نسختك من العقد والإيصالات عندك.'**
  String get rentUnlinkNote;

  /// No description provided for @rentStopSharingTitle.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف المشاركة؟'**
  String get rentStopSharingTitle;

  /// No description provided for @rentStopSharingBody.
  ///
  /// In ar, this message translates to:
  /// **'لن يرى {name} أي تحديث جديد على هذا العقد. لا يُحذف أي سجل سابق.'**
  String rentStopSharingBody(String name);

  /// No description provided for @rentStop.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get rentStop;

  /// No description provided for @spaceKindTrip.
  ///
  /// In ar, this message translates to:
  /// **'رحلة'**
  String get spaceKindTrip;

  /// No description provided for @spaceKindFlat.
  ///
  /// In ar, this message translates to:
  /// **'سكن مشترك'**
  String get spaceKindFlat;

  /// No description provided for @spaceKindFamily.
  ///
  /// In ar, this message translates to:
  /// **'عائلة'**
  String get spaceKindFamily;

  /// No description provided for @spaceKindFriends.
  ///
  /// In ar, this message translates to:
  /// **'أصدقاء'**
  String get spaceKindFriends;

  /// No description provided for @spaceKindProject.
  ///
  /// In ar, this message translates to:
  /// **'مشروع'**
  String get spaceKindProject;

  /// No description provided for @spaceKindOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get spaceKindOther;

  /// No description provided for @spaceCategoryFood.
  ///
  /// In ar, this message translates to:
  /// **'مطاعم'**
  String get spaceCategoryFood;

  /// No description provided for @spaceCategoryStay.
  ///
  /// In ar, this message translates to:
  /// **'سكن'**
  String get spaceCategoryStay;

  /// No description provided for @spaceCategoryTransport.
  ///
  /// In ar, this message translates to:
  /// **'مواصلات'**
  String get spaceCategoryTransport;

  /// No description provided for @spaceCategoryActivities.
  ///
  /// In ar, this message translates to:
  /// **'أنشطة'**
  String get spaceCategoryActivities;

  /// No description provided for @spaceCategoryGroceries.
  ///
  /// In ar, this message translates to:
  /// **'بقالة'**
  String get spaceCategoryGroceries;

  /// No description provided for @spaceCategoryUtilities.
  ///
  /// In ar, this message translates to:
  /// **'فواتير'**
  String get spaceCategoryUtilities;

  /// No description provided for @spaceCategoryOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get spaceCategoryOther;

  /// No description provided for @spaceNotFound.
  ///
  /// In ar, this message translates to:
  /// **'المساحة غير موجودة'**
  String get spaceNotFound;

  /// No description provided for @spaceExpenseNotFound.
  ///
  /// In ar, this message translates to:
  /// **'المصروف غير موجود'**
  String get spaceExpenseNotFound;

  /// No description provided for @spaceArchivedTitle.
  ///
  /// In ar, this message translates to:
  /// **'مساحات مؤرشفة'**
  String get spaceArchivedTitle;

  /// No description provided for @spaceNoArchived.
  ///
  /// In ar, this message translates to:
  /// **'لا مساحات مؤرشفة'**
  String get spaceNoArchived;

  /// No description provided for @spaceMembersCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عضو واحد} =2{عضوان} few{{count} أعضاء} many{{count} عضواً} other{{count} أعضاء}}'**
  String spaceMembersCount(num count);

  /// No description provided for @spaceWhoPaid.
  ///
  /// In ar, this message translates to:
  /// **'من دفع'**
  String get spaceWhoPaid;

  /// No description provided for @spaceShares.
  ///
  /// In ar, this message translates to:
  /// **'الحصص'**
  String get spaceShares;

  /// No description provided for @spaceGiftNoDebtNote.
  ///
  /// In ar, this message translates to:
  /// **'دفعة هدية — بلا ذمّة على أحد.'**
  String get spaceGiftNoDebtNote;

  /// No description provided for @spaceDeleteExpenseTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف المصروف؟'**
  String get spaceDeleteExpenseTitle;

  /// No description provided for @spaceDeleteExpenseBody.
  ///
  /// In ar, this message translates to:
  /// **'تُحذف حركته من «المال» أيضاً لو كانت مسجَّلة.'**
  String get spaceDeleteExpenseBody;

  /// No description provided for @spaceEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل المساحة'**
  String get spaceEditTitle;

  /// No description provided for @spaceName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم'**
  String get spaceName;

  /// No description provided for @spaceDate.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get spaceDate;

  /// No description provided for @spaceBudget.
  ///
  /// In ar, this message translates to:
  /// **'الميزانية'**
  String get spaceBudget;

  /// No description provided for @spaceSaveShort.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get spaceSaveShort;

  /// No description provided for @spaceFromReceipt.
  ///
  /// In ar, this message translates to:
  /// **'من إيصال'**
  String get spaceFromReceipt;

  /// No description provided for @spaceExpenseName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المصروف'**
  String get spaceExpenseName;

  /// No description provided for @spacePaid.
  ///
  /// In ar, this message translates to:
  /// **'دفع'**
  String get spacePaid;

  /// No description provided for @spacePeopleCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{شخص واحد} =2{شخصان} few{{count} أشخاص} many{{count} شخصاً} other{{count} أشخاص}}'**
  String spacePeopleCount(num count);

  /// No description provided for @spaceMoreThanOnePerson.
  ///
  /// In ar, this message translates to:
  /// **'أكثر من شخص'**
  String get spaceMoreThanOnePerson;

  /// No description provided for @spaceGiftPaymentNoDebt.
  ///
  /// In ar, this message translates to:
  /// **'دفعة هدية — بلا ذمّة'**
  String get spaceGiftPaymentNoDebt;

  /// No description provided for @spaceSplitMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة التقسيم'**
  String get spaceSplitMethod;

  /// No description provided for @spaceSplitEqual.
  ///
  /// In ar, this message translates to:
  /// **'بالتساوي'**
  String get spaceSplitEqual;

  /// No description provided for @spaceSplitExact.
  ///
  /// In ar, this message translates to:
  /// **'مبالغ'**
  String get spaceSplitExact;

  /// No description provided for @spaceSplitShares.
  ///
  /// In ar, this message translates to:
  /// **'حصص'**
  String get spaceSplitShares;

  /// No description provided for @spaceSplitForEveryone.
  ///
  /// In ar, this message translates to:
  /// **'عن الكل'**
  String get spaceSplitForEveryone;

  /// No description provided for @spaceSharesExceedTotal.
  ///
  /// In ar, this message translates to:
  /// **'الحصص أكبر من المبلغ بـ{amount}'**
  String spaceSharesExceedTotal(String amount);

  /// No description provided for @spaceRemainingUnassigned.
  ///
  /// In ar, this message translates to:
  /// **'باقي {amount} لم توزَّع'**
  String spaceRemainingUnassigned(String amount);

  /// No description provided for @spaceGuestSuffix.
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get spaceGuestSuffix;

  /// No description provided for @spaceEnterAmountHint.
  ///
  /// In ar, this message translates to:
  /// **'أدخل المبلغ لمعرفة الأثر على «المال» والذمم.'**
  String get spaceEnterAmountHint;

  /// No description provided for @spaceWillRecordGift.
  ///
  /// In ar, this message translates to:
  /// **'يُسجَّل {amount} مصروفاً هدية بلا ذمّة على أحد.'**
  String spaceWillRecordGift(String amount);

  /// No description provided for @spaceWillRecordDebtOnly.
  ///
  /// In ar, this message translates to:
  /// **'يُسجَّل {amount} ذمّة عليك بالمساحة، بلا حركة بحسابك.'**
  String spaceWillRecordDebtOnly(String amount);

  /// No description provided for @spaceWillRecordExpenseAndCredit.
  ///
  /// In ar, this message translates to:
  /// **'يُسجَّل {paid} مصروفاً في حسابك، و{credit} ذمّة لك على {count} {count, plural, =1{شخص} other{أشخاص}}.'**
  String spaceWillRecordExpenseAndCredit(String paid, String credit, num count);

  /// No description provided for @spaceExpenses.
  ///
  /// In ar, this message translates to:
  /// **'المصاريف'**
  String get spaceExpenses;

  /// No description provided for @spaceExpenseSingular.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get spaceExpenseSingular;

  /// No description provided for @spaceYourTurnTitle.
  ///
  /// In ar, this message translates to:
  /// **'دورك في مشتريات البيت'**
  String get spaceYourTurnTitle;

  /// No description provided for @spaceRecurringBills.
  ///
  /// In ar, this message translates to:
  /// **'فواتير متكرّرة'**
  String get spaceRecurringBills;

  /// No description provided for @spaceAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get spaceAdd;

  /// No description provided for @spaceNoRecurringBillsYet.
  ///
  /// In ar, this message translates to:
  /// **'لا فواتير متكرّرة بعد — إنترنت، كهرباء، إيجار...'**
  String get spaceNoRecurringBillsYet;

  /// No description provided for @spaceThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'هذا الشهر'**
  String get spaceThisMonth;

  /// No description provided for @spaceWhoPaidWhatNote.
  ///
  /// In ar, this message translates to:
  /// **'ما دفعه كل شخص من المصاريف المشتركة'**
  String get spaceWhoPaidWhatNote;

  /// No description provided for @spaceFairnessTurnNote.
  ///
  /// In ar, this message translates to:
  /// **'{most} دفع آخر مرّتين · {least} الأقل مساهمة'**
  String spaceFairnessTurnNote(String most, String least);

  /// No description provided for @spacePayerSuffix.
  ///
  /// In ar, this message translates to:
  /// **'يدفع {name}'**
  String spacePayerSuffix(String name);

  /// No description provided for @spaceLinkedToRentContract.
  ///
  /// In ar, this message translates to:
  /// **'مرتبط بعقد الإيجارات'**
  String get spaceLinkedToRentContract;

  /// No description provided for @spaceVariableAmount.
  ///
  /// In ar, this message translates to:
  /// **'مبلغ متغيّر'**
  String get spaceVariableAmount;

  /// No description provided for @spaceFixedMonthlyAmount.
  ///
  /// In ar, this message translates to:
  /// **'{amount} · شهرياً{payer}'**
  String spaceFixedMonthlyAmount(String amount, String payer);

  /// No description provided for @spaceDueDayOfMonth.
  ///
  /// In ar, this message translates to:
  /// **'يوم {day} من الشهر'**
  String spaceDueDayOfMonth(String day);

  /// No description provided for @spaceDeleteRecurringBillTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الفاتورة المتكرّرة؟'**
  String get spaceDeleteRecurringBillTitle;

  /// No description provided for @spaceRecurringBillTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة متكرّرة'**
  String get spaceRecurringBillTitle;

  /// No description provided for @spaceBillNameHint.
  ///
  /// In ar, this message translates to:
  /// **'إنترنت، كهرباء، إيجار...'**
  String get spaceBillNameHint;

  /// No description provided for @spaceAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get spaceAmount;

  /// No description provided for @spaceFixed.
  ///
  /// In ar, this message translates to:
  /// **'ثابت'**
  String get spaceFixed;

  /// No description provided for @spaceVariable.
  ///
  /// In ar, this message translates to:
  /// **'متغيّر'**
  String get spaceVariable;

  /// No description provided for @spaceDueDate.
  ///
  /// In ar, this message translates to:
  /// **'يوم الاستحقاق'**
  String get spaceDueDate;

  /// No description provided for @spaceWhoPays.
  ///
  /// In ar, this message translates to:
  /// **'من يدفع'**
  String get spaceWhoPays;

  /// No description provided for @spaceLinkToRentContract.
  ///
  /// In ar, this message translates to:
  /// **'ربط بعقد إيجار'**
  String get spaceLinkToRentContract;

  /// No description provided for @spaceNoLink.
  ///
  /// In ar, this message translates to:
  /// **'بلا ربط'**
  String get spaceNoLink;

  /// No description provided for @spaceNextInviteMembers.
  ///
  /// In ar, this message translates to:
  /// **'التالي: دعوة الأعضاء'**
  String get spaceNextInviteMembers;

  /// No description provided for @spaceCreateWithMembersCount.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء المساحة · {count, plural, =1{عضو واحد} =2{عضوان} few{{count} أعضاء} many{{count} عضواً} other{{count} أعضاء}}'**
  String spaceCreateWithMembersCount(num count);

  /// No description provided for @spaceNewSpace.
  ///
  /// In ar, this message translates to:
  /// **'مساحة جديدة'**
  String get spaceNewSpace;

  /// No description provided for @spaceNameHintTrip.
  ///
  /// In ar, this message translates to:
  /// **'مثال: رحلة العقبة'**
  String get spaceNameHintTrip;

  /// No description provided for @spaceNameHintFlat.
  ///
  /// In ar, this message translates to:
  /// **'مثال: شقة الجبيهة'**
  String get spaceNameHintFlat;

  /// No description provided for @spaceNameHintFamily.
  ///
  /// In ar, this message translates to:
  /// **'مثال: مصروف البيت'**
  String get spaceNameHintFamily;

  /// No description provided for @spaceNameHintGeneric.
  ///
  /// In ar, this message translates to:
  /// **'اسم المساحة'**
  String get spaceNameHintGeneric;

  /// No description provided for @spaceWorkMethod.
  ///
  /// In ar, this message translates to:
  /// **'طريقة العمل'**
  String get spaceWorkMethod;

  /// No description provided for @spaceModeSplitTitle.
  ///
  /// In ar, this message translates to:
  /// **'كلٌّ يدفع ونتحاسب'**
  String get spaceModeSplitTitle;

  /// No description provided for @spaceModeSplitBody.
  ///
  /// In ar, this message translates to:
  /// **'من يدفع يُسجّل، وذمّة تحسب من له ومن عليه.'**
  String get spaceModeSplitBody;

  /// No description provided for @spaceModePotTitle.
  ///
  /// In ar, this message translates to:
  /// **'صندوق مشترك'**
  String get spaceModePotTitle;

  /// No description provided for @spaceModePotBody.
  ///
  /// In ar, this message translates to:
  /// **'الكل يساهم في رصيد واحد، والمصاريف تُسحب منه.'**
  String get spaceModePotBody;

  /// No description provided for @spaceWhoIsWithYou.
  ///
  /// In ar, this message translates to:
  /// **'مَن معك؟'**
  String get spaceWhoIsWithYou;

  /// No description provided for @spaceAdminTag.
  ///
  /// In ar, this message translates to:
  /// **'مشرف'**
  String get spaceAdminTag;

  /// No description provided for @spaceGuest.
  ///
  /// In ar, this message translates to:
  /// **'ضيف'**
  String get spaceGuest;

  /// No description provided for @spaceFromYourContacts.
  ///
  /// In ar, this message translates to:
  /// **'من ذممك'**
  String get spaceFromYourContacts;

  /// No description provided for @spaceNoPeopleYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد أشخاص بقائمة «الناس» بعد'**
  String get spaceNoPeopleYet;

  /// No description provided for @spaceGuestInfoNote.
  ///
  /// In ar, this message translates to:
  /// **'الضيف يُحسب في التقسيم من الآن. يصله رابط، وعندما يسجّل تنتقل حصّته إلى حسابه.'**
  String get spaceGuestInfoNote;

  /// No description provided for @spaceGuestNameTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسم الضيف'**
  String get spaceGuestNameTitle;

  /// No description provided for @spaceGuestNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثال: دانة'**
  String get spaceGuestNameHint;

  /// No description provided for @spaceEnterName.
  ///
  /// In ar, this message translates to:
  /// **'اكتب اسم المساحة'**
  String get spaceEnterName;

  /// No description provided for @spaceYourBalanceInSpace.
  ///
  /// In ar, this message translates to:
  /// **'رصيدك في المساحة'**
  String get spaceYourBalanceInSpace;

  /// No description provided for @spaceOwedToYouShort.
  ///
  /// In ar, this message translates to:
  /// **'لك'**
  String get spaceOwedToYouShort;

  /// No description provided for @spaceOwedByYouShort.
  ///
  /// In ar, this message translates to:
  /// **'عليك'**
  String get spaceOwedByYouShort;

  /// No description provided for @spaceYouPaidAmount.
  ///
  /// In ar, this message translates to:
  /// **'دفعت {amount}'**
  String spaceYouPaidAmount(String amount);

  /// No description provided for @spaceYourShareAmount.
  ///
  /// In ar, this message translates to:
  /// **'حصّتك {amount}'**
  String spaceYourShareAmount(String amount);

  /// No description provided for @spaceSettleUp.
  ///
  /// In ar, this message translates to:
  /// **'تسوية'**
  String get spaceSettleUp;

  /// No description provided for @spaceRemindEveryone.
  ///
  /// In ar, this message translates to:
  /// **'تذكير الكل'**
  String get spaceRemindEveryone;

  /// No description provided for @spaceBalances.
  ///
  /// In ar, this message translates to:
  /// **'الأرصدة'**
  String get spaceBalances;

  /// No description provided for @spaceActivity.
  ///
  /// In ar, this message translates to:
  /// **'النشاط'**
  String get spaceActivity;

  /// No description provided for @spaceDayNumber.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {day}'**
  String spaceDayNumber(num day);

  /// No description provided for @spaceNoExpensesYet.
  ///
  /// In ar, this message translates to:
  /// **'لا مصاريف بعد'**
  String get spaceNoExpensesYet;

  /// No description provided for @spaceGiftPayerLine.
  ///
  /// In ar, this message translates to:
  /// **'{name} دفع عن الجميع · هديّة'**
  String spaceGiftPayerLine(String name);

  /// No description provided for @spaceYouPaidVerb.
  ///
  /// In ar, this message translates to:
  /// **'دفعتَ'**
  String get spaceYouPaidVerb;

  /// No description provided for @spacePersonPaidVerb.
  ///
  /// In ar, this message translates to:
  /// **'دفع {name}'**
  String spacePersonPaidVerb(String name);

  /// No description provided for @spacePayersCountLine.
  ///
  /// In ar, this message translates to:
  /// **'{count} دافعين · {amount}'**
  String spacePayersCountLine(num count, String amount);

  /// No description provided for @spaceNothing.
  ///
  /// In ar, this message translates to:
  /// **'لا شيء'**
  String get spaceNothing;

  /// No description provided for @spaceEven.
  ///
  /// In ar, this message translates to:
  /// **'متعادل'**
  String get spaceEven;

  /// No description provided for @spaceActivityAdded.
  ///
  /// In ar, this message translates to:
  /// **'{actor} أضاف «{title}»'**
  String spaceActivityAdded(String actor, String title);

  /// No description provided for @spaceActivityConfirmedReceipt.
  ///
  /// In ar, this message translates to:
  /// **'{to} أكّد استلام من {from}'**
  String spaceActivityConfirmedReceipt(String to, String from);

  /// No description provided for @spaceNoActivityYet.
  ///
  /// In ar, this message translates to:
  /// **'لا يوجد نشاط بعد.'**
  String get spaceNoActivityYet;

  /// No description provided for @spaceReminderSentToAll.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل تذكير لكل من عليه ذمّة'**
  String get spaceReminderSentToAll;

  /// No description provided for @spaceSignInToAcceptInvite.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الدخول وفعّل المزامنة السحابية لقبول دعوة مساحة.'**
  String get spaceSignInToAcceptInvite;

  /// No description provided for @spaceInviteCodeHint.
  ///
  /// In ar, this message translates to:
  /// **'الرمز يصلك من أحد الأعضاء — 6 أحرف وأرقام.'**
  String get spaceInviteCodeHint;

  /// No description provided for @spacePreviewInvite.
  ///
  /// In ar, this message translates to:
  /// **'عرض الدعوة'**
  String get spacePreviewInvite;

  /// No description provided for @spaceOneOfTheMembers.
  ///
  /// In ar, this message translates to:
  /// **'أحد الأعضاء'**
  String get spaceOneOfTheMembers;

  /// No description provided for @spaceInvitesYou.
  ///
  /// In ar, this message translates to:
  /// **'يدعوك'**
  String get spaceInvitesYou;

  /// No description provided for @spaceInvitePrivacyNote.
  ///
  /// In ar, this message translates to:
  /// **'مصاريفك بهالمساحة تدخل حساباتك عندك. لا يرى أحد حساباتك ولا مساحاتك الأخرى.'**
  String get spaceInvitePrivacyNote;

  /// No description provided for @spaceAcceptAndJoin.
  ///
  /// In ar, this message translates to:
  /// **'قبول والانضمام'**
  String get spaceAcceptAndJoin;

  /// No description provided for @spaceWhoPaidTitle.
  ///
  /// In ar, this message translates to:
  /// **'من دفع؟ · {amount} {currency}'**
  String spaceWhoPaidTitle(String amount, String currency);

  /// No description provided for @spaceSumOfTotal.
  ///
  /// In ar, this message translates to:
  /// **'{sum} من {total}'**
  String spaceSumOfTotal(String sum, String total);

  /// No description provided for @spaceRemainingAmount.
  ///
  /// In ar, this message translates to:
  /// **'باقٍ {amount}'**
  String spaceRemainingAmount(String amount);

  /// No description provided for @spaceExcessAmount.
  ///
  /// In ar, this message translates to:
  /// **'زيادة {amount}'**
  String spaceExcessAmount(String amount);

  /// No description provided for @spaceDistributeRemainingFirst.
  ///
  /// In ar, this message translates to:
  /// **'وزّع {amount} المتبقية أولاً'**
  String spaceDistributeRemainingFirst(String amount);

  /// No description provided for @spaceDone.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get spaceDone;

  /// No description provided for @spacePotSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'صندوق مشترك · {count, plural, =1{عضو واحد} =2{عضوان} few{{count} أعضاء} many{{count} عضواً} other{{count} أعضاء}}'**
  String spacePotSubtitle(num count);

  /// No description provided for @spaceSettings.
  ///
  /// In ar, this message translates to:
  /// **'الإعدادات'**
  String get spaceSettings;

  /// No description provided for @spaceInThePot.
  ///
  /// In ar, this message translates to:
  /// **'في الصندوق'**
  String get spaceInThePot;

  /// No description provided for @spaceSpentOfBudgetThisMonth.
  ///
  /// In ar, this message translates to:
  /// **'صُرف {spent} من {budget} هذا الشهر'**
  String spaceSpentOfBudgetThisMonth(String spent, String budget);

  /// No description provided for @spaceRunwayDays.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{يكفي نحو يوم} =2{يكفي نحو يومين} few{يكفي نحو {days} أيام} many{يكفي نحو {days} يوماً} other{يكفي نحو {days} يوم}}'**
  String spaceRunwayDays(num days);

  /// No description provided for @spaceDeposit.
  ///
  /// In ar, this message translates to:
  /// **'إيداع'**
  String get spaceDeposit;

  /// No description provided for @spaceWithdrawal.
  ///
  /// In ar, this message translates to:
  /// **'صرف'**
  String get spaceWithdrawal;

  /// No description provided for @spaceMonthContributions.
  ///
  /// In ar, this message translates to:
  /// **'مساهمات الشهر'**
  String get spaceMonthContributions;

  /// No description provided for @spaceLastSpent.
  ///
  /// In ar, this message translates to:
  /// **'آخر ما صُرف'**
  String get spaceLastSpent;

  /// No description provided for @spaceNoPotSpendingYet.
  ///
  /// In ar, this message translates to:
  /// **'لا مصاريف من الصندوق بعد.'**
  String get spaceNoPotSpendingYet;

  /// No description provided for @spacePersonalExpenseSuffix.
  ///
  /// In ar, this message translates to:
  /// **'مصروف شخصي'**
  String get spacePersonalExpenseSuffix;

  /// No description provided for @spaceReminderSentTo.
  ///
  /// In ar, this message translates to:
  /// **'أُرسل تذكير لـ{name}'**
  String spaceReminderSentTo(String name);

  /// No description provided for @spaceRemindShort.
  ///
  /// In ar, this message translates to:
  /// **'ذكّر'**
  String get spaceRemindShort;

  /// No description provided for @spaceDepositToPot.
  ///
  /// In ar, this message translates to:
  /// **'إيداع بالصندوق'**
  String get spaceDepositToPot;

  /// No description provided for @spaceWithdrawalFromPot.
  ///
  /// In ar, this message translates to:
  /// **'صرف من الصندوق'**
  String get spaceWithdrawalFromPot;

  /// No description provided for @spaceWhoContributed.
  ///
  /// In ar, this message translates to:
  /// **'مين ساهم'**
  String get spaceWhoContributed;

  /// No description provided for @spaceNote.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظة'**
  String get spaceNote;

  /// No description provided for @spaceMonthContributionHint.
  ///
  /// In ar, this message translates to:
  /// **'مساهمة الشهر'**
  String get spaceMonthContributionHint;

  /// No description provided for @spacePotSpendingHint.
  ///
  /// In ar, this message translates to:
  /// **'كارفور، فاتورة مياه...'**
  String get spacePotSpendingHint;

  /// No description provided for @spaceSplitByReceipt.
  ///
  /// In ar, this message translates to:
  /// **'تقسيم حسب الفاتورة'**
  String get spaceSplitByReceipt;

  /// No description provided for @spaceTapNamesUnderItem.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على الأسماء تحت كل بند'**
  String get spaceTapNamesUnderItem;

  /// No description provided for @spaceAddItem.
  ///
  /// In ar, this message translates to:
  /// **'إضافة بند'**
  String get spaceAddItem;

  /// No description provided for @spaceTaxAndServicePrefix.
  ///
  /// In ar, this message translates to:
  /// **'+ ضريبة وخدمة'**
  String get spaceTaxAndServicePrefix;

  /// No description provided for @spaceConfirmSplit.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد التقسيم'**
  String get spaceConfirmSplit;

  /// No description provided for @spacePhotographReceiptHint.
  ///
  /// In ar, this message translates to:
  /// **'صوّر الفاتورة أو اخترها من المعرض'**
  String get spacePhotographReceiptHint;

  /// No description provided for @spaceOnDeviceOcrNote.
  ///
  /// In ar, this message translates to:
  /// **'نقرأ البنود تلقائياً على جهازك — الصورة ما تغادره.'**
  String get spaceOnDeviceOcrNote;

  /// No description provided for @spaceCamera.
  ///
  /// In ar, this message translates to:
  /// **'كاميرا'**
  String get spaceCamera;

  /// No description provided for @spaceGallery.
  ///
  /// In ar, this message translates to:
  /// **'المعرض'**
  String get spaceGallery;

  /// No description provided for @spaceEnterItemsManually.
  ///
  /// In ar, this message translates to:
  /// **'إدخال البنود يدوياً'**
  String get spaceEnterItemsManually;

  /// No description provided for @spaceNoItemsRead.
  ///
  /// In ar, this message translates to:
  /// **'لم تُقرأ بنود'**
  String get spaceNoItemsRead;

  /// No description provided for @spaceItemsReadAutomatically.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{قُرئ بند واحد تلقائياً} =2{قُرئ بندان تلقائياً} few{قُرئت {count} بنود تلقائياً} many{قُرئ {count} بنداً تلقائياً} other{قُرئت {count} بنود تلقائياً}}'**
  String spaceItemsReadAutomatically(num count);

  /// No description provided for @spaceEveryoneTag.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get spaceEveryoneTag;

  /// No description provided for @spaceReceiptReadFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّرت قراءة الفاتورة — أدخل البنود يدوياً'**
  String get spaceReceiptReadFailed;

  /// No description provided for @spaceNewItem.
  ///
  /// In ar, this message translates to:
  /// **'بند جديد'**
  String get spaceNewItem;

  /// No description provided for @spaceReceiptDefaultTitle.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة'**
  String get spaceReceiptDefaultTitle;

  /// No description provided for @spaceSettingsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعدادات المساحة'**
  String get spaceSettingsTitle;

  /// No description provided for @spaceMembersCountHeading.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء · {count, plural, =1{عضو واحد} =2{عضوان} few{{count} أعضاء} many{{count} عضواً} other{{count} أعضاء}}'**
  String spaceMembersCountHeading(num count);

  /// No description provided for @spaceAddMember.
  ///
  /// In ar, this message translates to:
  /// **'إضافة عضو'**
  String get spaceAddMember;

  /// No description provided for @spaceSharingAndInvite.
  ///
  /// In ar, this message translates to:
  /// **'المشاركة والدعوة'**
  String get spaceSharingAndInvite;

  /// No description provided for @spaceShareWithOthers.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة مع الآخرين'**
  String get spaceShareWithOthers;

  /// No description provided for @spaceLeaveSpace.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة المساحة'**
  String get spaceLeaveSpace;

  /// No description provided for @spaceDeleteSpace.
  ///
  /// In ar, this message translates to:
  /// **'حذف المساحة'**
  String get spaceDeleteSpace;

  /// No description provided for @spaceGuestNoAccount.
  ///
  /// In ar, this message translates to:
  /// **'ضيف بلا حساب'**
  String get spaceGuestNoAccount;

  /// No description provided for @spaceRemoveMemberTitle.
  ///
  /// In ar, this message translates to:
  /// **'إزالة {name}؟'**
  String spaceRemoveMemberTitle(String name);

  /// No description provided for @spaceRemove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get spaceRemove;

  /// No description provided for @spaceInviteShareMessage.
  ///
  /// In ar, this message translates to:
  /// **'أدعوك لمساحة «{name}» في ذمّة. افتح ذمّة ← المال ← المساحات ← «لديّ رمز دعوة» وأدخل:\n{code}'**
  String spaceInviteShareMessage(String name, String code);

  /// No description provided for @spaceLeaveSpaceQuestion.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة المساحة؟'**
  String get spaceLeaveSpaceQuestion;

  /// No description provided for @spaceDeleteSpaceQuestion.
  ///
  /// In ar, this message translates to:
  /// **'حذف المساحة؟'**
  String get spaceDeleteSpaceQuestion;

  /// No description provided for @spaceLeaveSpaceNote.
  ///
  /// In ar, this message translates to:
  /// **'يبقى سجلّك بها كما هو، ويحتفظ الباقون بنسختهم.'**
  String get spaceLeaveSpaceNote;

  /// No description provided for @spaceDeleteSpaceNote.
  ///
  /// In ar, this message translates to:
  /// **'تبقى المصاريف المسجَّلة في «المال» كما هي.'**
  String get spaceDeleteSpaceNote;

  /// No description provided for @spaceLeaveShort.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة'**
  String get spaceLeaveShort;

  /// No description provided for @spaceSettleTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسوية {name}'**
  String spaceSettleTitle(String name);

  /// No description provided for @spaceExpensesCountSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{name} · {count, plural, =1{مصروف واحد} =2{مصروفان} few{{count} مصاريف} many{{count} مصروفاً} other{{count} مصروفاً}}'**
  String spaceExpensesCountSubtitle(String name, num count);

  /// No description provided for @spaceAllSettledNote.
  ///
  /// In ar, this message translates to:
  /// **'كل الأرصدة متعادلة — لا تحويلات مطلوبة.'**
  String get spaceAllSettledNote;

  /// No description provided for @spaceTransfersInsteadOf.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{تحويل واحد فقط} =2{تحويلان فقط} other{{count} تحويلات فقط}} بدل {theoretical}'**
  String spaceTransfersInsteadOf(num count, num theoretical);

  /// No description provided for @spaceSimplifiedDebtsNote.
  ///
  /// In ar, this message translates to:
  /// **'بسّطنا الذمم بين الأعضاء'**
  String get spaceSimplifiedDebtsNote;

  /// No description provided for @spaceRecordReceivedFrom.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل ما وصلك من {name}'**
  String spaceRecordReceivedFrom(String name);

  /// No description provided for @spaceSettlementRecordsIncomeNote.
  ///
  /// In ar, this message translates to:
  /// **'التسوية تُسجَّل دخلاً في حسابك وتُغلق الذمّة عند الطرفين.'**
  String get spaceSettlementRecordsIncomeNote;

  /// No description provided for @spaceMethodTransfer.
  ///
  /// In ar, this message translates to:
  /// **'تحويل'**
  String get spaceMethodTransfer;

  /// No description provided for @spaceMethodPartial.
  ///
  /// In ar, this message translates to:
  /// **'جزئي'**
  String get spaceMethodPartial;

  /// No description provided for @spaceFullAmount.
  ///
  /// In ar, this message translates to:
  /// **'كامل المبلغ'**
  String get spaceFullAmount;

  /// No description provided for @spaceReceivedConfirm.
  ///
  /// In ar, this message translates to:
  /// **'تم الاستلام'**
  String get spaceReceivedConfirm;

  /// No description provided for @spaceEnterValidAmount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً صحيحاً'**
  String get spaceEnterValidAmount;

  /// No description provided for @spaceSharingRequiresSignIn.
  ///
  /// In ar, this message translates to:
  /// **'المشاركة تتطلّب تسجيل الدخول'**
  String get spaceSharingRequiresSignIn;

  /// No description provided for @spaceShareSpaceTitle.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة «{name}»'**
  String spaceShareSpaceTitle(String name);

  /// No description provided for @spaceLocalMembersWillMove.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{عضو محلي واحد سينتقل} =2{عضوان محليان سينتقلان} other{{count} أعضاء محليون سينتقلون}} للمساحة المشتركة'**
  String spaceLocalMembersWillMove(num count);

  /// No description provided for @spaceLocalMembersGuestNote.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء المحليون (بدون حساب فعلي) يبقون كضيوف — يدعوهم الأعضاء الحقيقيون لاحقاً بنفس رمز المساحة.'**
  String get spaceLocalMembersGuestNote;

  /// No description provided for @spaceCodeCreatedOnSend.
  ///
  /// In ar, this message translates to:
  /// **'يُنشأ الرمز عند الإرسال'**
  String get spaceCodeCreatedOnSend;

  /// No description provided for @spaceCopy.
  ///
  /// In ar, this message translates to:
  /// **'نسخ'**
  String get spaceCopy;

  /// No description provided for @spaceSendInvite.
  ///
  /// In ar, this message translates to:
  /// **'إرسال الدعوة'**
  String get spaceSendInvite;

  /// No description provided for @spaceInviteCodeCopied.
  ///
  /// In ar, this message translates to:
  /// **'نُسخ رمز الدعوة'**
  String get spaceInviteCodeCopied;

  /// No description provided for @spaceStatisticsTitle.
  ///
  /// In ar, this message translates to:
  /// **'إحصائيات {name}'**
  String spaceStatisticsTitle(String name);

  /// No description provided for @spaceTotalExpenses.
  ///
  /// In ar, this message translates to:
  /// **'إجمالي المصاريف'**
  String get spaceTotalExpenses;

  /// No description provided for @spacePerPersonAmount.
  ///
  /// In ar, this message translates to:
  /// **'نحو {amount} للشخص'**
  String spacePerPersonAmount(String amount);

  /// No description provided for @spaceExpensesCountShort.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{مصروف واحد} =2{مصروفان} few{{count} مصاريف} many{{count} مصروفاً} other{{count} مصروفاً}}'**
  String spaceExpensesCountShort(num count);

  /// No description provided for @spaceByCategory.
  ///
  /// In ar, this message translates to:
  /// **'حسب الفئة'**
  String get spaceByCategory;

  /// No description provided for @spaceByMember.
  ///
  /// In ar, this message translates to:
  /// **'حسب العضو'**
  String get spaceByMember;

  /// No description provided for @spaceShare.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة'**
  String get spaceShare;

  /// No description provided for @spaceTripEnded.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الرحلة'**
  String get spaceTripEnded;

  /// No description provided for @spaceDaysCount.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{يوم واحد} =2{يومان} few{{count} أيام} many{{count} يوماً} other{{count} يوم}}'**
  String spaceDaysCount(num count);

  /// No description provided for @spaceSummaryTitle.
  ///
  /// In ar, this message translates to:
  /// **'ملخّص المساحة'**
  String get spaceSummaryTitle;

  /// No description provided for @spaceCostTotal.
  ///
  /// In ar, this message translates to:
  /// **'{name} كلّفت {amount} {currency}'**
  String spaceCostTotal(String name, String amount, String currency);

  /// No description provided for @spaceUnderBudgetBy.
  ///
  /// In ar, this message translates to:
  /// **'أقل من الميزانية بـ{amount}'**
  String spaceUnderBudgetBy(String amount);

  /// No description provided for @spaceOverBudgetBy.
  ///
  /// In ar, this message translates to:
  /// **'أكثر من الميزانية بـ{amount}'**
  String spaceOverBudgetBy(String amount);

  /// No description provided for @spaceTopPayer.
  ///
  /// In ar, this message translates to:
  /// **'الأكثر دفعاً'**
  String get spaceTopPayer;

  /// No description provided for @spaceMostExpensiveDay.
  ///
  /// In ar, this message translates to:
  /// **'أغلى يوم'**
  String get spaceMostExpensiveDay;

  /// No description provided for @spaceAllSettledAmongEveryone.
  ///
  /// In ar, this message translates to:
  /// **'تمّت التسوية بين الجميع'**
  String get spaceAllSettledAmongEveryone;

  /// No description provided for @spaceStillUnsettled.
  ///
  /// In ar, this message translates to:
  /// **'لسا في ذمم غير مسوّاة'**
  String get spaceStillUnsettled;

  /// No description provided for @spaceUnarchive.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الأرشفة'**
  String get spaceUnarchive;

  /// No description provided for @spaceArchiveSpace.
  ///
  /// In ar, this message translates to:
  /// **'أرشفة المساحة'**
  String get spaceArchiveSpace;

  /// No description provided for @spaceShareSummaryAsPdf.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة الملخّص كـ PDF'**
  String get spaceShareSummaryAsPdf;

  /// No description provided for @spaceStatistics.
  ///
  /// In ar, this message translates to:
  /// **'الإحصائيات'**
  String get spaceStatistics;

  /// No description provided for @spacesTitle.
  ///
  /// In ar, this message translates to:
  /// **'المساحات'**
  String get spacesTitle;

  /// No description provided for @spaceHaveInviteCode.
  ///
  /// In ar, this message translates to:
  /// **'لديّ رمز دعوة'**
  String get spaceHaveInviteCode;

  /// No description provided for @spaceStartFirstSpace.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ أول مساحة مشتركة'**
  String get spaceStartFirstSpace;

  /// No description provided for @spaceEmptyStateBody.
  ///
  /// In ar, this message translates to:
  /// **'رحلة، سكن مشترك، أو عائلة — كل مصروف يُقسَّم لحظة إضافته، والتسوية تصير بأقل عدد تحويلات.'**
  String get spaceEmptyStateBody;

  /// No description provided for @spaceHaveInviteCodeQuestion.
  ///
  /// In ar, this message translates to:
  /// **'لديك رمز دعوة؟'**
  String get spaceHaveInviteCodeQuestion;

  /// No description provided for @spaceOwedToYouAcrossSpaces.
  ///
  /// In ar, this message translates to:
  /// **'لك في كل المساحات'**
  String get spaceOwedToYouAcrossSpaces;

  /// No description provided for @spaceArchivedCount.
  ///
  /// In ar, this message translates to:
  /// **'مساحات مؤرشفة · {count}'**
  String spaceArchivedCount(num count);

  /// No description provided for @spaceNoActivityShort.
  ///
  /// In ar, this message translates to:
  /// **'لا نشاط بعد'**
  String get spaceNoActivityShort;

  /// No description provided for @spaceLastActivity.
  ///
  /// In ar, this message translates to:
  /// **'آخر نشاط {date}'**
  String spaceLastActivity(String date);

  /// No description provided for @spaceSpentOfBudget.
  ///
  /// In ar, this message translates to:
  /// **'{spent} من ميزانية {budget} {currency}'**
  String spaceSpentOfBudget(String spent, String budget, String currency);

  /// No description provided for @spaceEndsToday.
  ///
  /// In ar, this message translates to:
  /// **'ينتهي اليوم'**
  String get spaceEndsToday;

  /// No description provided for @spaceDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{باقي يوم واحد} =2{باقي يومان} few{باقي {count} أيام} many{باقي {count} يوماً} other{باقي {count} يوم}}'**
  String spaceDaysLeft(num count);

  /// No description provided for @debtsAndPeopleShortcut.
  ///
  /// In ar, this message translates to:
  /// **'الديون والأشخاص'**
  String get debtsAndPeopleShortcut;

  /// No description provided for @sharedSpacesShortcut.
  ///
  /// In ar, this message translates to:
  /// **'المساحات'**
  String get sharedSpacesShortcut;

  /// No description provided for @searchByNoteOrPerson.
  ///
  /// In ar, this message translates to:
  /// **'ابحث بالملاحظة أو الشخص'**
  String get searchByNoteOrPerson;

  /// No description provided for @personShort.
  ///
  /// In ar, this message translates to:
  /// **'شخص'**
  String get personShort;

  /// No description provided for @needsFollowUp.
  ///
  /// In ar, this message translates to:
  /// **'بحاجة لمتابعة'**
  String get needsFollowUp;

  /// No description provided for @theRest.
  ///
  /// In ar, this message translates to:
  /// **'الباقي'**
  String get theRest;

  /// No description provided for @owedToMeTotal.
  ///
  /// In ar, this message translates to:
  /// **'لك عند الناس'**
  String get owedToMeTotal;

  /// No description provided for @owedByMeTotal.
  ///
  /// In ar, this message translates to:
  /// **'عليك للناس'**
  String get owedByMeTotal;

  /// No description provided for @netInYourFavor.
  ///
  /// In ar, this message translates to:
  /// **'الصافي {amount} لصالحك'**
  String netInYourFavor(String amount);

  /// No description provided for @netAgainstYou.
  ///
  /// In ar, this message translates to:
  /// **'الصافي {amount} عليك'**
  String netAgainstYou(String amount);

  /// No description provided for @recordFirstDebt.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول ذمّة'**
  String get recordFirstDebt;

  /// No description provided for @recordFirstDebtHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف شخص أعطيته أو أخذت منه مصاري، وذمّة بتحفظ الحساب وبتذكّر الطرفين.'**
  String get recordFirstDebtHint;

  /// No description provided for @addPersonAction.
  ///
  /// In ar, this message translates to:
  /// **'إضافة شخص'**
  String get addPersonAction;

  /// No description provided for @chooseFromContacts.
  ///
  /// In ar, this message translates to:
  /// **'اختيار من جهات الاتصال'**
  String get chooseFromContacts;

  /// No description provided for @orStartWith.
  ///
  /// In ar, this message translates to:
  /// **'أو ابدأ بـ'**
  String get orStartWith;

  /// No description provided for @iGaveSomeoneMoney.
  ///
  /// In ar, this message translates to:
  /// **'أعطيت حدا مصاري'**
  String get iGaveSomeoneMoney;

  /// No description provided for @iTookMoneyFromSomeone.
  ///
  /// In ar, this message translates to:
  /// **'أخذت من حدا مصاري'**
  String get iTookMoneyFromSomeone;

  /// No description provided for @sharedExpenseWithGroup.
  ///
  /// In ar, this message translates to:
  /// **'مصروف مشترك مع مجموعة'**
  String get sharedExpenseWithGroup;

  /// No description provided for @contactPickFailed.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر اختيار جهة الاتصال'**
  String get contactPickFailed;

  /// No description provided for @owedToMeShort.
  ///
  /// In ar, this message translates to:
  /// **'لك'**
  String get owedToMeShort;

  /// No description provided for @owedByMeShort.
  ///
  /// In ar, this message translates to:
  /// **'عليك'**
  String get owedByMeShort;

  /// No description provided for @overdueByDays.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{متأخر يوماً} =2{متأخر يومين} few{متأخر {days} أيام} many{متأخر {days} يوماً} other{متأخر {days} يوم}}'**
  String overdueByDays(num days);

  /// No description provided for @dueTodayLabel.
  ///
  /// In ar, this message translates to:
  /// **'مستحق اليوم'**
  String get dueTodayLabel;

  /// No description provided for @dueInDaysLabel.
  ///
  /// In ar, this message translates to:
  /// **'{days, plural, =1{مستحق بعد يوم} =2{مستحق بعد يومين} few{مستحق بعد {days} أيام} many{مستحق بعد {days} يوماً} other{مستحق بعد {days} يوم}}'**
  String dueInDaysLabel(num days);

  /// No description provided for @billShort.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة'**
  String get billShort;

  /// No description provided for @overdueSection.
  ///
  /// In ar, this message translates to:
  /// **'متأخرة'**
  String get overdueSection;

  /// No description provided for @thisWeekSection.
  ///
  /// In ar, this message translates to:
  /// **'هذا الأسبوع'**
  String get thisWeekSection;

  /// No description provided for @laterSection.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get laterSection;

  /// No description provided for @dueWithin7Days.
  ///
  /// In ar, this message translates to:
  /// **'مستحق خلال 7 أيام'**
  String get dueWithin7Days;

  /// No description provided for @billsCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{فاتورة واحدة} =2{فاتورتان} few{{count} فواتير} many{{count} فاتورة} other{{count} فواتير}}'**
  String billsCountLabel(num count);

  /// No description provided for @overdueCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'{count, plural, =1{متأخرة واحدة} =2{متأخرتان} few{{count} متأخرة} many{{count} متأخرة} other{{count} متأخرة}}'**
  String overdueCountLabel(num count);

  /// No description provided for @wasDueOn.
  ///
  /// In ar, this message translates to:
  /// **'كان مستحق {date}'**
  String wasDueOn(String date);

  /// No description provided for @electricityBill.
  ///
  /// In ar, this message translates to:
  /// **'كهرباء'**
  String get electricityBill;

  /// No description provided for @waterBill.
  ///
  /// In ar, this message translates to:
  /// **'مياه'**
  String get waterBill;

  /// No description provided for @internetBill.
  ///
  /// In ar, this message translates to:
  /// **'إنترنت'**
  String get internetBill;

  /// No description provided for @mobileBill.
  ///
  /// In ar, this message translates to:
  /// **'موبايل'**
  String get mobileBill;

  /// No description provided for @gasBill.
  ///
  /// In ar, this message translates to:
  /// **'غاز'**
  String get gasBill;

  /// No description provided for @schoolInstallmentBill.
  ///
  /// In ar, this message translates to:
  /// **'قسط مدرسة'**
  String get schoolInstallmentBill;

  /// No description provided for @noBillsYet.
  ///
  /// In ar, this message translates to:
  /// **'ما في فواتير لسا'**
  String get noBillsYet;

  /// No description provided for @noBillsYetHint.
  ///
  /// In ar, this message translates to:
  /// **'أضف فواتيرك الشهرية، وذمّة بتذكّرك قبل موعدها وبتسجّلها بمصاريفك لما تدفعها.'**
  String get noBillsYetHint;

  /// No description provided for @startWithOneOfThese.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بواحدة من هدول'**
  String get startWithOneOfThese;

  /// No description provided for @scanBill.
  ///
  /// In ar, this message translates to:
  /// **'تصوير فاتورة'**
  String get scanBill;

  /// No description provided for @createAccountAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء حساب'**
  String get createAccountAction;

  /// No description provided for @accountTypeSetting.
  ///
  /// In ar, this message translates to:
  /// **'نوع الحساب'**
  String get accountTypeSetting;

  /// No description provided for @accountTypeBusinessHint.
  ///
  /// In ar, this message translates to:
  /// **'التبديل لا يحذف أي بيانات'**
  String get accountTypeBusinessHint;

  /// No description provided for @accountTypePersonalHint.
  ///
  /// In ar, this message translates to:
  /// **'التبديل لا يحذف أي بيانات'**
  String get accountTypePersonalHint;

  /// No description provided for @accountTypeBusiness.
  ///
  /// In ar, this message translates to:
  /// **'أعمال'**
  String get accountTypeBusiness;

  /// No description provided for @accountTypePersonal.
  ///
  /// In ar, this message translates to:
  /// **'شخصي'**
  String get accountTypePersonal;

  /// No description provided for @privateModeSetting.
  ///
  /// In ar, this message translates to:
  /// **'الوضع الخاص'**
  String get privateModeSetting;

  /// No description provided for @privateModeHint.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء المبالغ في كل الشاشات'**
  String get privateModeHint;

  /// No description provided for @appLockSetting.
  ///
  /// In ar, this message translates to:
  /// **'قفل التطبيق'**
  String get appLockSetting;

  /// No description provided for @appLockOnHint.
  ///
  /// In ar, this message translates to:
  /// **'Face ID أو بصمة الإصبع'**
  String get appLockOnHint;

  /// No description provided for @autoLockSetting.
  ///
  /// In ar, this message translates to:
  /// **'القفل التلقائي'**
  String get autoLockSetting;

  /// No description provided for @autoLockAfterMinute.
  ///
  /// In ar, this message translates to:
  /// **'بعد دقيقة'**
  String get autoLockAfterMinute;

  /// No description provided for @sectionNotifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get sectionNotifications;

  /// No description provided for @remindersSetting.
  ///
  /// In ar, this message translates to:
  /// **'التذكيرات'**
  String get remindersSetting;

  /// No description provided for @enabledLabel.
  ///
  /// In ar, this message translates to:
  /// **'مفعّلة'**
  String get enabledLabel;

  /// No description provided for @sectionPreferences.
  ///
  /// In ar, this message translates to:
  /// **'التفضيلات'**
  String get sectionPreferences;

  /// No description provided for @defaultCurrencySetting.
  ///
  /// In ar, this message translates to:
  /// **'العملة الافتراضية'**
  String get defaultCurrencySetting;

  /// No description provided for @defaultCurrencyHint.
  ///
  /// In ar, this message translates to:
  /// **'العملة المستعملة بكل الشاشات'**
  String get defaultCurrencyHint;

  /// No description provided for @backupAndRestoreSetting.
  ///
  /// In ar, this message translates to:
  /// **'النسخ الاحتياطي والاستعادة'**
  String get backupAndRestoreSetting;

  /// No description provided for @editHistorySetting.
  ///
  /// In ar, this message translates to:
  /// **'سجلّ التعديلات'**
  String get editHistorySetting;

  /// No description provided for @sectionSupport.
  ///
  /// In ar, this message translates to:
  /// **'الدعم'**
  String get sectionSupport;

  /// No description provided for @helpAndSupportSetting.
  ///
  /// In ar, this message translates to:
  /// **'المساعدة والدعم'**
  String get helpAndSupportSetting;

  /// No description provided for @privacyAndTermsSetting.
  ///
  /// In ar, this message translates to:
  /// **'الخصوصية والشروط'**
  String get privacyAndTermsSetting;

  /// No description provided for @aboutVersionLine.
  ///
  /// In ar, this message translates to:
  /// **'ذمّة · الإصدار {version}'**
  String aboutVersionLine(String version);

  /// No description provided for @couldNotOpenLink.
  ///
  /// In ar, this message translates to:
  /// **'تعذّر فتح الرابط'**
  String get couldNotOpenLink;

  /// No description provided for @letsStart.
  ///
  /// In ar, this message translates to:
  /// **'لنبدأ'**
  String get letsStart;

  /// No description provided for @welcomeToApp.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً بك في ذمّة'**
  String get welcomeToApp;

  /// No description provided for @needsYourAttention.
  ///
  /// In ar, this message translates to:
  /// **'يحتاج انتباهك'**
  String get needsYourAttention;

  /// No description provided for @allCountLabel.
  ///
  /// In ar, this message translates to:
  /// **'الكل · {count}'**
  String allCountLabel(num count);

  /// No description provided for @viewAllAction.
  ///
  /// In ar, this message translates to:
  /// **'عرض الكل'**
  String get viewAllAction;

  /// No description provided for @remindAction.
  ///
  /// In ar, this message translates to:
  /// **'ذكّره'**
  String get remindAction;

  /// No description provided for @viewAction.
  ///
  /// In ar, this message translates to:
  /// **'عرض'**
  String get viewAction;

  /// No description provided for @expenseAction.
  ///
  /// In ar, this message translates to:
  /// **'مصروف'**
  String get expenseAction;

  /// No description provided for @incomeAction.
  ///
  /// In ar, this message translates to:
  /// **'دخل'**
  String get incomeAction;

  /// No description provided for @newDebtAction.
  ///
  /// In ar, this message translates to:
  /// **'ذمّة جديدة'**
  String get newDebtAction;

  /// No description provided for @scanAction.
  ///
  /// In ar, this message translates to:
  /// **'تصوير'**
  String get scanAction;

  /// No description provided for @setUpYourThimmah.
  ///
  /// In ar, this message translates to:
  /// **'جهّز ذمّتك'**
  String get setUpYourThimmah;

  /// No description provided for @stepOfThree.
  ///
  /// In ar, this message translates to:
  /// **'{step} من 3'**
  String stepOfThree(num step);

  /// No description provided for @addCurrentBalance.
  ///
  /// In ar, this message translates to:
  /// **'أضف رصيدك الحالي'**
  String get addCurrentBalance;

  /// No description provided for @addCurrentBalanceHint.
  ///
  /// In ar, this message translates to:
  /// **'نقد أو حساب بنكي'**
  String get addCurrentBalanceHint;

  /// No description provided for @recordFirstDebtStep.
  ///
  /// In ar, this message translates to:
  /// **'سجّل أول ذمّة'**
  String get recordFirstDebtStep;

  /// No description provided for @recordFirstDebtStepHint.
  ///
  /// In ar, this message translates to:
  /// **'مين إلك عنده أو مين إله عندك'**
  String get recordFirstDebtStepHint;

  /// No description provided for @addBillOrRentStep.
  ///
  /// In ar, this message translates to:
  /// **'أضف فاتورة أو إيجار'**
  String get addBillOrRentStep;

  /// No description provided for @addBillOrRentStepHint.
  ///
  /// In ar, this message translates to:
  /// **'وذمّة بتذكّرك قبل الموعد'**
  String get addBillOrRentStepHint;

  /// No description provided for @startAction.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ'**
  String get startAction;

  /// No description provided for @autoLockImmediate.
  ///
  /// In ar, this message translates to:
  /// **'فوراً'**
  String get autoLockImmediate;

  /// No description provided for @autoLockOneMinute.
  ///
  /// In ar, this message translates to:
  /// **'بعد دقيقة'**
  String get autoLockOneMinute;

  /// No description provided for @autoLockFiveMinutes.
  ///
  /// In ar, this message translates to:
  /// **'بعد 5 دقائق'**
  String get autoLockFiveMinutes;

  /// No description provided for @autoLockFifteenMinutes.
  ///
  /// In ar, this message translates to:
  /// **'بعد 15 دقيقة'**
  String get autoLockFifteenMinutes;

  /// No description provided for @orSeparator.
  ///
  /// In ar, this message translates to:
  /// **'أو'**
  String get orSeparator;

  /// No description provided for @pcPasteTooltip.
  ///
  /// In ar, this message translates to:
  /// **'لصق رسالة'**
  String get pcPasteTooltip;

  /// No description provided for @pcEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما في عمليات جديدة'**
  String get pcEmptyTitle;

  /// No description provided for @pcEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'لما توصلك رسالة دفع من البنك رح تظهر هون لتأكّدها.'**
  String get pcEmptyBody;

  /// No description provided for @pcPendingCount.
  ///
  /// In ar, this message translates to:
  /// **'بانتظار التأكيد ({count})'**
  String pcPendingCount(Object count);

  /// No description provided for @pcPasteTitle.
  ///
  /// In ar, this message translates to:
  /// **'لصق رسالة من البنك'**
  String get pcPasteTitle;

  /// No description provided for @pcPasteHint.
  ///
  /// In ar, this message translates to:
  /// **'تم خصم 25.500 د.أ من بطاقتك لدى …'**
  String get pcPasteHint;

  /// No description provided for @commonCancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get commonCancel;

  /// No description provided for @pcAnalyze.
  ///
  /// In ar, this message translates to:
  /// **'تحليل'**
  String get pcAnalyze;

  /// No description provided for @pcNoPaymentFound.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نلاقي عملية دفع واضحة بهالرسالة'**
  String get pcNoPaymentFound;

  /// No description provided for @pcAlreadyAdded.
  ///
  /// In ar, this message translates to:
  /// **'هالرسالة انضافت قبل هيك'**
  String get pcAlreadyAdded;

  /// No description provided for @pcAddAccountFirst.
  ///
  /// In ar, this message translates to:
  /// **'أضف حساباً أولاً من شاشة المال'**
  String get pcAddAccountFirst;

  /// No description provided for @pcStatusGranted.
  ///
  /// In ar, this message translates to:
  /// **'الالتقاط التلقائي مفعّل'**
  String get pcStatusGranted;

  /// No description provided for @pcStatusNotGranted.
  ///
  /// In ar, this message translates to:
  /// **'الالتقاط التلقائي غير مفعّل'**
  String get pcStatusNotGranted;

  /// No description provided for @pcStatusShortcuts.
  ///
  /// In ar, this message translates to:
  /// **'الالتقاط عبر الاختصارات'**
  String get pcStatusShortcuts;

  /// No description provided for @pcStatusUnsupported.
  ///
  /// In ar, this message translates to:
  /// **'الالتقاط التلقائي غير متاح هنا'**
  String get pcStatusUnsupported;

  /// No description provided for @pcPrivacy.
  ///
  /// In ar, this message translates to:
  /// **'الرسائل تُقرأ على جهازك فقط ولا تُرفع لأي خادم.'**
  String get pcPrivacy;

  /// No description provided for @pcGrantedBody.
  ///
  /// In ar, this message translates to:
  /// **'أي رسالة دفع من البنك بتوصل لهاتفك رح تظهر هون، ومعها إشعار لتأكيدها.'**
  String get pcGrantedBody;

  /// No description provided for @pcNotGrantedBody.
  ///
  /// In ar, this message translates to:
  /// **'اسمح لذمّتي بقراءة إشعارات تطبيق الرسائل حتى نلتقط رسائل البنك أول ما توصل. منقرأ بس الرسائل اللي فيها مبلغ وكلمات دفع، والباقي ما بينحفظ.'**
  String get pcNotGrantedBody;

  /// No description provided for @pcEnableInSettings.
  ///
  /// In ar, this message translates to:
  /// **'فعّل من الإعدادات'**
  String get pcEnableInSettings;

  /// No description provided for @pcShortcutsCollapsed.
  ///
  /// In ar, this message translates to:
  /// **'أتمتة الاختصارات بتبعتلنا رسائل البنك تلقائياً.'**
  String get pcShortcutsCollapsed;

  /// No description provided for @pcShortcutsIntro.
  ///
  /// In ar, this message translates to:
  /// **'iPhone ما بيسمح للتطبيقات تقرأ الرسائل، بس فيك تخلّي تطبيق «الاختصارات» يبعتها لذمّتي تلقائياً (مرة وحدة بس):'**
  String get pcShortcutsIntro;

  /// No description provided for @pcShortcutsStep1.
  ///
  /// In ar, this message translates to:
  /// **'افتح تطبيق «الاختصارات» ← «الأتمتة» ← «أتمتة جديدة».'**
  String get pcShortcutsStep1;

  /// No description provided for @pcShortcutsStep2.
  ///
  /// In ar, this message translates to:
  /// **'اختر «رسالة»، وبخانة «تحتوي على» اكتب كلمة بتتكرر برسائل البنك (مثلاً: خصم أو شراء)، أو اختر المرسل.'**
  String get pcShortcutsStep2;

  /// No description provided for @pcShortcutsStep3.
  ///
  /// In ar, this message translates to:
  /// **'اختر «تشغيل فوراً».'**
  String get pcShortcutsStep3;

  /// No description provided for @pcShortcutsStep4.
  ///
  /// In ar, this message translates to:
  /// **'أضف إجراء «سجّل رسالة دفع» من ذمّتي، وخلّي «الرسالة» = «مدخل الاختصار».'**
  String get pcShortcutsStep4;

  /// No description provided for @pcShortcutsFooter.
  ///
  /// In ar, this message translates to:
  /// **'كرّر الأتمتة لكل كلمة أو بنك بدك ياه. يحتاج iOS 17 أو أحدث للتشغيل بلا تأكيد.'**
  String get pcShortcutsFooter;

  /// No description provided for @pcUnsupportedBody.
  ///
  /// In ar, this message translates to:
  /// **'الالتقاط التلقائي متاح على Android وiPhone (iOS 16+). فيك تلصق نص رسالة البنك يدوياً من الزر فوق.'**
  String get pcUnsupportedBody;

  /// No description provided for @pcMatchesBill.
  ///
  /// In ar, this message translates to:
  /// **'تطابق فاتورة: {name}'**
  String pcMatchesBill(Object name);

  /// No description provided for @pcDismiss.
  ///
  /// In ar, this message translates to:
  /// **'تجاهل'**
  String get pcDismiss;

  /// No description provided for @pcRecord.
  ///
  /// In ar, this message translates to:
  /// **'سجّل'**
  String get pcRecord;

  /// No description provided for @pcConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد العملية'**
  String get pcConfirmTitle;

  /// No description provided for @pcAmount.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ'**
  String get pcAmount;

  /// No description provided for @pcDescription.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get pcDescription;

  /// No description provided for @commonAccount.
  ///
  /// In ar, this message translates to:
  /// **'الحساب'**
  String get commonAccount;

  /// No description provided for @commonCategory.
  ///
  /// In ar, this message translates to:
  /// **'التصنيف'**
  String get commonCategory;

  /// No description provided for @pcPayBillOptional.
  ///
  /// In ar, this message translates to:
  /// **'تسديد فاتورة (اختياري)'**
  String get pcPayBillOptional;

  /// No description provided for @pcNoBill.
  ///
  /// In ar, this message translates to:
  /// **'بدون فاتورة'**
  String get pcNoBill;

  /// No description provided for @pcBillWillBePaid.
  ///
  /// In ar, this message translates to:
  /// **'رح تتعلّم الفاتورة مدفوعة.'**
  String get pcBillWillBePaid;

  /// No description provided for @pcRecordInMoney.
  ///
  /// In ar, this message translates to:
  /// **'سجّل بالمال'**
  String get pcRecordInMoney;

  /// No description provided for @pcInvalidAmount.
  ///
  /// In ar, this message translates to:
  /// **'أدخل مبلغاً صحيحاً أكبر من صفر'**
  String get pcInvalidAmount;

  /// No description provided for @pcRecordedBillPaid.
  ///
  /// In ar, this message translates to:
  /// **'تم التسجيل وتعليم الفاتورة مدفوعة'**
  String get pcRecordedBillPaid;

  /// No description provided for @pcRecorded.
  ///
  /// In ar, this message translates to:
  /// **'تم تسجيل العملية'**
  String get pcRecorded;

  /// No description provided for @pcBillNote.
  ///
  /// In ar, this message translates to:
  /// **'فاتورة: {name}'**
  String pcBillNote(Object name);

  /// No description provided for @scJoinByCode.
  ///
  /// In ar, this message translates to:
  /// **'انضم برمز'**
  String get scJoinByCode;

  /// No description provided for @scNewCircle.
  ///
  /// In ar, this message translates to:
  /// **'جمعية جديدة'**
  String get scNewCircle;

  /// No description provided for @scFinishedCircles.
  ///
  /// In ar, this message translates to:
  /// **'جمعيات منتهية'**
  String get scFinishedCircles;

  /// No description provided for @scEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'نظّم جمعيتك'**
  String get scEmptyTitle;

  /// No description provided for @scEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سجّل الأعضاء وترتيب القبض، وتابع مين دفع بكل دور. منذكّرك بموعد دفعتك ويوم قبضك، وبتظهر كلها بالتقويم.'**
  String get scEmptyBody;

  /// No description provided for @scCreateCircle.
  ///
  /// In ar, this message translates to:
  /// **'أنشئ جمعية'**
  String get scCreateCircle;

  /// No description provided for @scCardSubtitle.
  ///
  /// In ar, this message translates to:
  /// **'{count} أعضاء · {amount} {frequency}'**
  String scCardSubtitle(Object count, Object amount, Object frequency);

  /// No description provided for @scPerRound.
  ///
  /// In ar, this message translates to:
  /// **'لكل دور'**
  String get scPerRound;

  /// No description provided for @scFinished.
  ///
  /// In ar, this message translates to:
  /// **'خلصت الجمعية ✔ — {rounds} أدوار'**
  String scFinished(Object rounds);

  /// No description provided for @scCurrentRound.
  ///
  /// In ar, this message translates to:
  /// **'الدور {round} من {rounds}: {name} · {date}'**
  String scCurrentRound(Object round, Object rounds, Object name, Object date);

  /// No description provided for @scYourTurnNow.
  ///
  /// In ar, this message translates to:
  /// **'دورك الآن'**
  String get scYourTurnNow;

  /// No description provided for @scYourTurnOn.
  ///
  /// In ar, this message translates to:
  /// **'دورك {date}'**
  String scYourTurnOn(Object date);

  /// No description provided for @scWeekly.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعياً'**
  String get scWeekly;

  /// No description provided for @scBiweekly.
  ///
  /// In ar, this message translates to:
  /// **'كل أسبوعين'**
  String get scBiweekly;

  /// No description provided for @scMonthly.
  ///
  /// In ar, this message translates to:
  /// **'شهرياً'**
  String get scMonthly;

  /// No description provided for @scInvalidCode.
  ///
  /// In ar, this message translates to:
  /// **'الرمز غير صحيح أو انتهت صلاحيته'**
  String get scInvalidCode;

  /// No description provided for @scJoinTitle.
  ///
  /// In ar, this message translates to:
  /// **'انضم لجمعية'**
  String get scJoinTitle;

  /// No description provided for @scJoinNeedsLogin.
  ///
  /// In ar, this message translates to:
  /// **'الجمعية المشتركة مربوطة بحسابك: بعد الدخول بتختار اسمك من الأعضاء وبتشوف دورك ودفعاتك على جهازك.'**
  String get scJoinNeedsLogin;

  /// No description provided for @scSignIn.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get scSignIn;

  /// No description provided for @scJoinPrompt.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رمز الدعوة اللي بعتلك ياه منظّم الجمعية.'**
  String get scJoinPrompt;

  /// No description provided for @scOrganizerSuffix.
  ///
  /// In ar, this message translates to:
  /// **' · المنظّم {name}'**
  String scOrganizerSuffix(Object name);

  /// No description provided for @scWhoAreYou.
  ///
  /// In ar, this message translates to:
  /// **'إنت مين بالجمعية؟'**
  String get scWhoAreYou;

  /// No description provided for @scAlreadyJoined.
  ///
  /// In ar, this message translates to:
  /// **'انضم مسبقاً'**
  String get scAlreadyJoined;

  /// No description provided for @scRoundN.
  ///
  /// In ar, this message translates to:
  /// **'الدور {round}'**
  String scRoundN(Object round);

  /// No description provided for @scJoinAction.
  ///
  /// In ar, this message translates to:
  /// **'انضم للجمعية'**
  String get scJoinAction;

  /// No description provided for @scMe.
  ///
  /// In ar, this message translates to:
  /// **'أنا'**
  String get scMe;

  /// No description provided for @scContactsFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نفتح جهات الاتصال'**
  String get scContactsFailed;

  /// No description provided for @scNoMorePeople.
  ///
  /// In ar, this message translates to:
  /// **'ما في أشخاص إضافيين بقائمة «الناس»'**
  String get scNoMorePeople;

  /// No description provided for @scAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get scAdd;

  /// No description provided for @scShuffled.
  ///
  /// In ar, this message translates to:
  /// **'تمت القرعة — رتّبنا الأدوار عشوائياً'**
  String get scShuffled;

  /// No description provided for @scMemberName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العضو'**
  String get scMemberName;

  /// No description provided for @scSave.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get scSave;

  /// No description provided for @scEditCircle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الجمعية'**
  String get scEditCircle;

  /// No description provided for @scCircleName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الجمعية'**
  String get scCircleName;

  /// No description provided for @scCircleNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: جمعية الشغل'**
  String get scCircleNameHint;

  /// No description provided for @scContribution.
  ///
  /// In ar, this message translates to:
  /// **'دفعة كل عضو'**
  String get scContribution;

  /// No description provided for @scFirstRoundDate.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ أول دور'**
  String get scFirstRoundDate;

  /// No description provided for @scFormSummary.
  ///
  /// In ar, this message translates to:
  /// **'{rounds} أدوار · كل دور بيقبض {pot} · آخر دور {date}'**
  String scFormSummary(Object rounds, Object pot, Object date);

  /// No description provided for @scMembersInOrder.
  ///
  /// In ar, this message translates to:
  /// **'الأعضاء بترتيب القبض ({count})'**
  String scMembersInOrder(Object count);

  /// No description provided for @scDraw.
  ///
  /// In ar, this message translates to:
  /// **'قرعة'**
  String get scDraw;

  /// No description provided for @scReorderHint.
  ///
  /// In ar, this message translates to:
  /// **'اسحب ⠿ لتغيير الترتيب · اضغط على العضو لتعديل اسمه'**
  String get scReorderHint;

  /// No description provided for @scReorderWarning.
  ///
  /// In ar, this message translates to:
  /// **'تنبيه: تغيير الترتيب بعد تسجيل دفعات بيغيّر مين صاحب كل دور.'**
  String get scReorderWarning;

  /// No description provided for @scThisIsMe.
  ///
  /// In ar, this message translates to:
  /// **'هذا أنا'**
  String get scThisIsMe;

  /// No description provided for @scRemove.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get scRemove;

  /// No description provided for @scNewMemberHint.
  ///
  /// In ar, this message translates to:
  /// **'اسم عضو جديد'**
  String get scNewMemberHint;

  /// No description provided for @scFromContacts.
  ///
  /// In ar, this message translates to:
  /// **'من جهات الاتصال'**
  String get scFromContacts;

  /// No description provided for @scFromPeople.
  ///
  /// In ar, this message translates to:
  /// **'من «الناس»'**
  String get scFromPeople;

  /// No description provided for @scRemindMe.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني بمواعيد الدفع والقبض'**
  String get scRemindMe;

  /// No description provided for @scNotesOptional.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات (اختياري)'**
  String get scNotesOptional;

  /// No description provided for @scCreateAction.
  ///
  /// In ar, this message translates to:
  /// **'إنشاء الجمعية'**
  String get scCreateAction;

  /// No description provided for @scSaveChanges.
  ///
  /// In ar, this message translates to:
  /// **'حفظ التعديلات'**
  String get scSaveChanges;

  /// No description provided for @scNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الجمعية غير موجودة'**
  String get scNotFound;

  /// No description provided for @scInviteMembers.
  ///
  /// In ar, this message translates to:
  /// **'دعوة الأعضاء'**
  String get scInviteMembers;

  /// No description provided for @scShareSummary.
  ///
  /// In ar, this message translates to:
  /// **'مشاركة ملخّص'**
  String get scShareSummary;

  /// No description provided for @scEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get scEdit;

  /// No description provided for @scLeaveCircle.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة الجمعية'**
  String get scLeaveCircle;

  /// No description provided for @scDeleteCircle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الجمعية'**
  String get scDeleteCircle;

  /// No description provided for @scRounds.
  ///
  /// In ar, this message translates to:
  /// **'الأدوار'**
  String get scRounds;

  /// No description provided for @scLeaveConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة الجمعية؟'**
  String get scLeaveConfirmTitle;

  /// No description provided for @scDeleteConfirmTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف الجمعية؟'**
  String get scDeleteConfirmTitle;

  /// No description provided for @scLeaveConfirmBody.
  ///
  /// In ar, this message translates to:
  /// **'رح تختفي «{name}» من جهازك. الجمعية بتضل عند المنظّم وباقي الأعضاء.'**
  String scLeaveConfirmBody(Object name);

  /// No description provided for @scDeleteSharedBody.
  ///
  /// In ar, this message translates to:
  /// **'رح تنحذف «{name}» عند كل الأعضاء مع سجل دفعاتها. العمليات اللي سجّلتها بالمال ما بتنحذف.'**
  String scDeleteSharedBody(Object name);

  /// No description provided for @scDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'رح تنحذف «{name}» وكل سجل دفعاتها. العمليات اللي سجّلتها بالمال ما بتنحذف.'**
  String scDeleteBody(Object name);

  /// No description provided for @scLeave.
  ///
  /// In ar, this message translates to:
  /// **'مغادرة'**
  String get scLeave;

  /// No description provided for @scDelete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get scDelete;

  /// No description provided for @scSharedOrganizer.
  ///
  /// In ar, this message translates to:
  /// **'جمعية مشتركة — إنت المنظّم. الأعضاء بيشوفوا التحديثات على أجهزتهم.'**
  String get scSharedOrganizer;

  /// No description provided for @scSharedRemoved.
  ///
  /// In ar, this message translates to:
  /// **'جمعية مشتركة — خانتك انشالت من الجمعية، فيك تغادرها.'**
  String get scSharedRemoved;

  /// No description provided for @scSharedMember.
  ///
  /// In ar, this message translates to:
  /// **'جمعية مشتركة — بتقدر تعلّم دفعتك إنت، والباقي عند المنظّم.'**
  String get scSharedMember;

  /// No description provided for @scShareTitle.
  ///
  /// In ar, this message translates to:
  /// **'شارك الجمعية مع الأعضاء'**
  String get scShareTitle;

  /// No description provided for @scShareNeedsLogin.
  ///
  /// In ar, this message translates to:
  /// **'حتى يشوف كل عضو الجمعية ودفعاته على جهازه، لازم تسجّل دخولك أول. لحد هداك فيك تشارك ملخّصاً نصّياً.'**
  String get scShareNeedsLogin;

  /// No description provided for @scLater.
  ///
  /// In ar, this message translates to:
  /// **'لاحقاً'**
  String get scLater;

  /// No description provided for @scInviteHowTo.
  ///
  /// In ar, this message translates to:
  /// **'كل عضو بيفتح ذمّتي ← الجمعيات ← «انضم برمز»، وبيختار اسمه من القائمة.'**
  String get scInviteHowTo;

  /// No description provided for @scRetry.
  ///
  /// In ar, this message translates to:
  /// **'إعادة المحاولة'**
  String get scRetry;

  /// No description provided for @scValid7Days.
  ///
  /// In ar, this message translates to:
  /// **'صالح لمدة 7 أيام'**
  String get scValid7Days;

  /// No description provided for @scSendInvite.
  ///
  /// In ar, this message translates to:
  /// **'أرسل الدعوة'**
  String get scSendInvite;

  /// No description provided for @scInviteMessage.
  ///
  /// In ar, this message translates to:
  /// **'انضم لجمعية «{name}» على ذمّتي.\nرمز الدعوة: {code}\nأو افتح الرابط: thimmah://app/circles/join?code={code}'**
  String scInviteMessage(Object name, Object code);

  /// No description provided for @scNewCode.
  ///
  /// In ar, this message translates to:
  /// **'رمز جديد'**
  String get scNewCode;

  /// No description provided for @scPotPerRound.
  ///
  /// In ar, this message translates to:
  /// **'المبلغ لكل دور'**
  String get scPotPerRound;

  /// No description provided for @scStatContribution.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة'**
  String get scStatContribution;

  /// No description provided for @scStatProgress.
  ///
  /// In ar, this message translates to:
  /// **'التقدّم'**
  String get scStatProgress;

  /// No description provided for @scStatMyTurn.
  ///
  /// In ar, this message translates to:
  /// **'دوري'**
  String get scStatMyTurn;

  /// No description provided for @scYourPayout.
  ///
  /// In ar, this message translates to:
  /// **'دورك تقبض 🎉'**
  String get scYourPayout;

  /// No description provided for @scRecipient.
  ///
  /// In ar, this message translates to:
  /// **'يقبض: {name}'**
  String scRecipient(Object name);

  /// No description provided for @scPaidCount.
  ///
  /// In ar, this message translates to:
  /// **'دفع {paid} من {total}'**
  String scPaidCount(Object paid, Object total);

  /// No description provided for @scUnmarkAll.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء تعليم الكل'**
  String get scUnmarkAll;

  /// No description provided for @scMarkAllPaid.
  ///
  /// In ar, this message translates to:
  /// **'علّم الكل دافع'**
  String get scMarkAllPaid;

  /// No description provided for @scRoundPaidOut.
  ///
  /// In ar, this message translates to:
  /// **'انسلّم مبلغ هالدور'**
  String get scRoundPaidOut;

  /// No description provided for @scOrganizerConfirmsPayout.
  ///
  /// In ar, this message translates to:
  /// **'المنظّم بيأكّد تسليم المبلغ'**
  String get scOrganizerConfirmsPayout;

  /// No description provided for @scPaidOutToYouUndo.
  ///
  /// In ar, this message translates to:
  /// **'انسلّم المبلغ لك (تراجع)'**
  String get scPaidOutToYouUndo;

  /// No description provided for @scPaidOutToUndo.
  ///
  /// In ar, this message translates to:
  /// **'انسلّم المبلغ لـ {name} (تراجع)'**
  String scPaidOutToUndo(Object name);

  /// No description provided for @scIReceivedPayout.
  ///
  /// In ar, this message translates to:
  /// **'استلمت مبلغ الجمعية'**
  String get scIReceivedPayout;

  /// No description provided for @scHandedOver.
  ///
  /// In ar, this message translates to:
  /// **'تم تسليم {amount} لـ{name}'**
  String scHandedOver(Object amount, Object name);

  /// No description provided for @scNameIsMe.
  ///
  /// In ar, this message translates to:
  /// **'{name} (أنا)'**
  String scNameIsMe(Object name);

  /// No description provided for @scPaid.
  ///
  /// In ar, this message translates to:
  /// **'دفع'**
  String get scPaid;

  /// No description provided for @scNotPaidYet.
  ///
  /// In ar, this message translates to:
  /// **'لسا ما دفع'**
  String get scNotPaidYet;

  /// No description provided for @scRemindToPay.
  ///
  /// In ar, this message translates to:
  /// **'تذكير بالدفع'**
  String get scRemindToPay;

  /// No description provided for @scReminderMessage.
  ///
  /// In ar, this message translates to:
  /// **'مرحبا {name}، تذكير بدفعة جمعية «{circle}» (الدور {round}): {amount}'**
  String scReminderMessage(Object name, Object circle, Object round, Object amount);

  /// No description provided for @scRecordPayoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل القبض بالمال؟'**
  String get scRecordPayoutTitle;

  /// No description provided for @scRecordPaymentTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل دفعتك بالمال؟'**
  String get scRecordPaymentTitle;

  /// No description provided for @scRecordIncomeBody.
  ///
  /// In ar, this message translates to:
  /// **'دخل بقيمة {amount} تحت تصنيف «{category}».'**
  String scRecordIncomeBody(Object amount, Object category);

  /// No description provided for @scRecordExpenseBody.
  ///
  /// In ar, this message translates to:
  /// **'مصروف بقيمة {amount} تحت تصنيف «{category}».'**
  String scRecordExpenseBody(Object amount, Object category);

  /// No description provided for @scNo.
  ///
  /// In ar, this message translates to:
  /// **'لا'**
  String get scNo;

  /// No description provided for @scRecordedInMoney.
  ///
  /// In ar, this message translates to:
  /// **'انسجّلت بالمال'**
  String get scRecordedInMoney;

  /// No description provided for @scEventMyPayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعتك · الدور {round}'**
  String scEventMyPayment(Object round);

  /// No description provided for @scEventMyPayout.
  ///
  /// In ar, this message translates to:
  /// **'دورك تقبض'**
  String get scEventMyPayout;

  /// No description provided for @scNotePayout.
  ///
  /// In ar, this message translates to:
  /// **'قبض جمعية: {name}'**
  String scNotePayout(Object name);

  /// No description provided for @scNotePayment.
  ///
  /// In ar, this message translates to:
  /// **'دفعة جمعية: {name} (الدور {round})'**
  String scNotePayment(Object name, Object round);

  /// No description provided for @scReminderPayTitle.
  ///
  /// In ar, this message translates to:
  /// **'دفعة جمعية «{name}»'**
  String scReminderPayTitle(Object name);

  /// No description provided for @scReminderPayBody.
  ///
  /// In ar, this message translates to:
  /// **'اليوم موعد دفعتك (الدور {round})'**
  String scReminderPayBody(Object round);

  /// No description provided for @scReminderPayoutTitle.
  ///
  /// In ar, this message translates to:
  /// **'جمعية «{name}»'**
  String scReminderPayoutTitle(Object name);

  /// No description provided for @scReminderMyPayoutBody.
  ///
  /// In ar, this message translates to:
  /// **'اليوم دورك تقبض الجمعية 🎉'**
  String get scReminderMyPayoutBody;

  /// No description provided for @scReminderPayoutBody.
  ///
  /// In ar, this message translates to:
  /// **'اليوم دور {name} يقبض'**
  String scReminderPayoutBody(Object name);

  /// No description provided for @subsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الاشتراكات'**
  String get subsTitle;

  /// No description provided for @subsPerMonth.
  ///
  /// In ar, this message translates to:
  /// **'بالشهر'**
  String get subsPerMonth;

  /// No description provided for @subsPerYear.
  ///
  /// In ar, this message translates to:
  /// **'بالسنة'**
  String get subsPerYear;

  /// No description provided for @subsActiveCount.
  ///
  /// In ar, this message translates to:
  /// **'{count} فعّالة'**
  String subsActiveCount(Object count);

  /// No description provided for @subsActiveWithWeek.
  ///
  /// In ar, this message translates to:
  /// **'{count} فعّالة · {amount} هالأسبوع'**
  String subsActiveWithWeek(Object count, Object amount);

  /// No description provided for @subsYours.
  ///
  /// In ar, this message translates to:
  /// **'اشتراكاتك'**
  String get subsYours;

  /// No description provided for @subsPaused.
  ///
  /// In ar, this message translates to:
  /// **'موقوفة'**
  String get subsPaused;

  /// No description provided for @subsPause.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف مؤقت'**
  String get subsPause;

  /// No description provided for @subsResume.
  ///
  /// In ar, this message translates to:
  /// **'استئناف'**
  String get subsResume;

  /// No description provided for @subsPausedLabel.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get subsPausedLabel;

  /// No description provided for @subsDueToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم'**
  String get subsDueToday;

  /// No description provided for @subsDueInDays.
  ///
  /// In ar, this message translates to:
  /// **'خلال {days} يوم'**
  String subsDueInDays(Object days);

  /// No description provided for @subsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ما في اشتراكات'**
  String get subsEmptyTitle;

  /// No description provided for @subsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'أضف نتفلكس، سبوتيفاي، النادي… ومنذكّرك قبل كل تجديد.'**
  String get subsEmptyBody;

  /// No description provided for @subsNameHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: Netflix'**
  String get subsNameHint;

  /// No description provided for @subsNextRenewal.
  ///
  /// In ar, this message translates to:
  /// **'التجديد الجاي'**
  String get subsNextRenewal;

  /// No description provided for @recurrenceDailyShort.
  ///
  /// In ar, this message translates to:
  /// **'يومي'**
  String get recurrenceDailyShort;

  /// No description provided for @recurrenceWeeklyShort.
  ///
  /// In ar, this message translates to:
  /// **'أسبوعي'**
  String get recurrenceWeeklyShort;

  /// No description provided for @recurrenceMonthlyShort.
  ///
  /// In ar, this message translates to:
  /// **'شهري'**
  String get recurrenceMonthlyShort;

  /// No description provided for @recurrenceYearlyShort.
  ///
  /// In ar, this message translates to:
  /// **'سنوي'**
  String get recurrenceYearlyShort;

  /// No description provided for @instTitle.
  ///
  /// In ar, this message translates to:
  /// **'الأقساط'**
  String get instTitle;

  /// No description provided for @instLabel.
  ///
  /// In ar, this message translates to:
  /// **'قسط'**
  String get instLabel;

  /// No description provided for @instAdd.
  ///
  /// In ar, this message translates to:
  /// **'إضافة قسط'**
  String get instAdd;

  /// No description provided for @instEdit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل القسط'**
  String get instEdit;

  /// No description provided for @instMonthlyTotal.
  ///
  /// In ar, this message translates to:
  /// **'الأقساط الشهرية'**
  String get instMonthlyTotal;

  /// No description provided for @instDropsTo.
  ///
  /// In ar, this message translates to:
  /// **'رح تنزل لـ {amount} خلال {months} شهر'**
  String instDropsTo(Object amount, Object months);

  /// No description provided for @instRemaining.
  ///
  /// In ar, this message translates to:
  /// **'المتبقّي'**
  String get instRemaining;

  /// No description provided for @instActive.
  ///
  /// In ar, this message translates to:
  /// **'نشط'**
  String get instActive;

  /// No description provided for @instComingUp.
  ///
  /// In ar, this message translates to:
  /// **'قادم قريباً'**
  String get instComingUp;

  /// No description provided for @instYours.
  ///
  /// In ar, this message translates to:
  /// **'أقساطك'**
  String get instYours;

  /// No description provided for @instFinishedSection.
  ///
  /// In ar, this message translates to:
  /// **'أقساط مكتملة'**
  String get instFinishedSection;

  /// No description provided for @instFinished.
  ///
  /// In ar, this message translates to:
  /// **'اكتمل'**
  String get instFinished;

  /// No description provided for @instOverdueDays.
  ///
  /// In ar, this message translates to:
  /// **'متأخر {days} يوم'**
  String instOverdueDays(Object days);

  /// No description provided for @instPaidOf.
  ///
  /// In ar, this message translates to:
  /// **'{paid} من {total} دفعة'**
  String instPaidOf(Object paid, Object total);

  /// No description provided for @instPaymentOf.
  ///
  /// In ar, this message translates to:
  /// **'دفعة {index} من {total}'**
  String instPaymentOf(Object index, Object total);

  /// No description provided for @instEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'كل أقساطك بمكان واحد'**
  String get instEmptyTitle;

  /// No description provided for @instEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'جهاز بالتقسيط، تابي، تمارا، قرض… سجّلهم ومنذكّرك قبل كل دفعة ومنحسبلك قديش باقي.'**
  String get instEmptyBody;

  /// No description provided for @instNotFound.
  ///
  /// In ar, this message translates to:
  /// **'القسط غير موجود'**
  String get instNotFound;

  /// No description provided for @instPaidVia.
  ///
  /// In ar, this message translates to:
  /// **'بتدفع لـ {provider}'**
  String instPaidVia(Object provider);

  /// No description provided for @instAllPaid.
  ///
  /// In ar, this message translates to:
  /// **'انسدّ بالكامل 🎉'**
  String get instAllPaid;

  /// No description provided for @instNextDue.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة الجاية: {when}'**
  String instNextDue(Object when);

  /// No description provided for @instTotalCost.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي'**
  String get instTotalCost;

  /// No description provided for @instRemainingPayments.
  ///
  /// In ar, this message translates to:
  /// **'دفعات باقية'**
  String get instRemainingPayments;

  /// No description provided for @instExpectedEnd.
  ///
  /// In ar, this message translates to:
  /// **'الانتهاء المتوقّع: {date}'**
  String instExpectedEnd(Object date);

  /// No description provided for @instFirstPayment.
  ///
  /// In ar, this message translates to:
  /// **'أول دفعة'**
  String get instFirstPayment;

  /// No description provided for @instLastPayment.
  ///
  /// In ar, this message translates to:
  /// **'آخر دفعة'**
  String get instLastPayment;

  /// No description provided for @instMarkPaid.
  ///
  /// In ar, this message translates to:
  /// **'سدّدت الدفعة {number}'**
  String instMarkPaid(Object number);

  /// No description provided for @instUndoLast.
  ///
  /// In ar, this message translates to:
  /// **'تراجع عن آخر دفعة'**
  String get instUndoLast;

  /// No description provided for @instRecordExpense.
  ///
  /// In ar, this message translates to:
  /// **'سجّل {amount} كمصروف بالمال'**
  String instRecordExpense(Object amount);

  /// No description provided for @instDeleteTitle.
  ///
  /// In ar, this message translates to:
  /// **'حذف القسط؟'**
  String get instDeleteTitle;

  /// No description provided for @instDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'رح ينحذف «{name}». العمليات اللي سجّلتها بالمال ما بتنحذف.'**
  String instDeleteBody(Object name);

  /// No description provided for @instWhatFor.
  ///
  /// In ar, this message translates to:
  /// **'شو القسط؟'**
  String get instWhatFor;

  /// No description provided for @instWhatForHint.
  ///
  /// In ar, this message translates to:
  /// **'مثلاً: iPhone 17 Pro'**
  String get instWhatForHint;

  /// No description provided for @instProvider.
  ///
  /// In ar, this message translates to:
  /// **'الجهة (اختياري)'**
  String get instProvider;

  /// No description provided for @instProviderHint.
  ///
  /// In ar, this message translates to:
  /// **'Tabby، البنك، المعرض…'**
  String get instProviderHint;

  /// No description provided for @instMonthlyAmount.
  ///
  /// In ar, this message translates to:
  /// **'القسط الشهري'**
  String get instMonthlyAmount;

  /// No description provided for @instTotalPayments.
  ///
  /// In ar, this message translates to:
  /// **'عدد الدفعات'**
  String get instTotalPayments;

  /// No description provided for @instAlreadyPaid.
  ///
  /// In ar, this message translates to:
  /// **'دفعات مسدّدة'**
  String get instAlreadyPaid;

  /// No description provided for @instFormSummary.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي {total} · باقي {remaining} · آخر دفعة {date}'**
  String instFormSummary(Object total, Object remaining, Object date);

  /// No description provided for @instPaysFrom.
  ///
  /// In ar, this message translates to:
  /// **'بتندفع من حساب'**
  String get instPaysFrom;

  /// No description provided for @instNoAccount.
  ///
  /// In ar, this message translates to:
  /// **'بدون حساب محدد'**
  String get instNoAccount;

  /// No description provided for @instRemindMe.
  ///
  /// In ar, this message translates to:
  /// **'ذكّرني بموعد كل دفعة'**
  String get instRemindMe;

  /// No description provided for @instTransactionNote.
  ///
  /// In ar, this message translates to:
  /// **'قسط: {name} ({number}/{total})'**
  String instTransactionNote(Object name, Object number, Object total);

  /// No description provided for @instReminderTitle.
  ///
  /// In ar, this message translates to:
  /// **'قسط «{name}»'**
  String instReminderTitle(Object name);

  /// No description provided for @instReminderBody.
  ///
  /// In ar, this message translates to:
  /// **'اليوم موعد الدفعة {number} من {total} ({amount})'**
  String instReminderBody(Object number, Object total, Object amount);

  /// No description provided for @goalNotFound.
  ///
  /// In ar, this message translates to:
  /// **'الهدف غير موجود'**
  String get goalNotFound;

  /// No description provided for @goalOfWithDays.
  ///
  /// In ar, this message translates to:
  /// **'من {target} · باقي {days} يوم'**
  String goalOfWithDays(Object target, Object days);

  /// No description provided for @goalOfDeadlinePassed.
  ///
  /// In ar, this message translates to:
  /// **'من {target} · فات الموعد'**
  String goalOfDeadlinePassed(Object target);

  /// No description provided for @goalAddMoney.
  ///
  /// In ar, this message translates to:
  /// **'أضف فلوس'**
  String get goalAddMoney;

  /// No description provided for @goalWithdraw.
  ///
  /// In ar, this message translates to:
  /// **'اسحب'**
  String get goalWithdraw;

  /// No description provided for @goalNeedMonthly.
  ///
  /// In ar, this message translates to:
  /// **'محتاج {amount} شهرياً عشان تلحق'**
  String goalNeedMonthly(Object amount);

  /// No description provided for @goalReached.
  ///
  /// In ar, this message translates to:
  /// **'وصلت لهدفك 🎉'**
  String get goalReached;

  /// No description provided for @goalReachedShort.
  ///
  /// In ar, this message translates to:
  /// **'تحقّق'**
  String get goalReachedShort;

  /// No description provided for @goalBalanceOverTime.
  ///
  /// In ar, this message translates to:
  /// **'اللي أضفته'**
  String get goalBalanceOverTime;

  /// No description provided for @goalContributions.
  ///
  /// In ar, this message translates to:
  /// **'المساهمات'**
  String get goalContributions;

  /// No description provided for @goalNoContributions.
  ///
  /// In ar, this message translates to:
  /// **'أول ما تضيف فلوس للهدف رح تظهر هون.'**
  String get goalNoContributions;

  /// No description provided for @goalAddTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف لـ «{name}»'**
  String goalAddTitle(Object name);

  /// No description provided for @goalWithdrawTitle.
  ///
  /// In ar, this message translates to:
  /// **'اسحب من «{name}»'**
  String goalWithdrawTitle(Object name);

  /// No description provided for @goalMonthlyChip.
  ///
  /// In ar, this message translates to:
  /// **'المطلوب {amount}'**
  String goalMonthlyChip(Object amount);

  /// No description provided for @goalEditTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعديل الهدف'**
  String get goalEditTitle;

  /// No description provided for @goalDeadline.
  ///
  /// In ar, this message translates to:
  /// **'الموعد'**
  String get goalDeadline;

  /// No description provided for @goalDeleteBody.
  ///
  /// In ar, this message translates to:
  /// **'رح ينحذف «{name}» مع سجل مساهماته.'**
  String goalDeleteBody(Object name);

  /// No description provided for @goalsTotalSaved.
  ///
  /// In ar, this message translates to:
  /// **'الإجمالي اللي ادّخرته'**
  String get goalsTotalSaved;

  /// No description provided for @goalsPercentOf.
  ///
  /// In ar, this message translates to:
  /// **'{percent}% من {target}'**
  String goalsPercentOf(Object percent, Object target);

  /// No description provided for @goalsYours.
  ///
  /// In ar, this message translates to:
  /// **'أهدافك'**
  String get goalsYours;

  /// No description provided for @goalsEmptyTitle.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ بهدف'**
  String get goalsEmptyTitle;

  /// No description provided for @goalsEmptyBody.
  ///
  /// In ar, this message translates to:
  /// **'سيارة، سفر، صندوق طوارئ… حدّد المبلغ والموعد ومنقلّك قديش لازم تحط كل شهر.'**
  String get goalsEmptyBody;

  /// No description provided for @goalsRowProgress.
  ///
  /// In ar, this message translates to:
  /// **'{saved} من {target}'**
  String goalsRowProgress(Object saved, Object target);

  /// No description provided for @goalDaysLeft.
  ///
  /// In ar, this message translates to:
  /// **'باقي {days} يوم'**
  String goalDaysLeft(Object days);

  /// No description provided for @goalOverdue.
  ///
  /// In ar, this message translates to:
  /// **'فات الموعد'**
  String get goalOverdue;

  /// No description provided for @pcHeroEyebrow.
  ///
  /// In ar, this message translates to:
  /// **'تتبّع تلقائي'**
  String get pcHeroEyebrow;

  /// No description provided for @pcHeroLine1.
  ///
  /// In ar, this message translates to:
  /// **'كل عملية.'**
  String get pcHeroLine1;

  /// No description provided for @pcHeroLine2.
  ///
  /// In ar, this message translates to:
  /// **'تتسجّل تلقائياً.'**
  String get pcHeroLine2;

  /// No description provided for @pcHeroBody.
  ///
  /// In ar, this message translates to:
  /// **'رسالة من البنك أو دفعة بالموبايل؟ بتوصلك هون جاهزة، وإنت بس بتأكّد.'**
  String get pcHeroBody;

  /// No description provided for @pcSourceSms.
  ///
  /// In ar, this message translates to:
  /// **'رسائل البنك'**
  String get pcSourceSms;

  /// No description provided for @pcSourceBankApps.
  ///
  /// In ar, this message translates to:
  /// **'تطبيقات البنوك والمحافظ'**
  String get pcSourceBankApps;

  /// No description provided for @pcSourceApplePay.
  ///
  /// In ar, this message translates to:
  /// **'Apple Pay'**
  String get pcSourceApplePay;

  /// No description provided for @pcSourcePaste.
  ///
  /// In ar, this message translates to:
  /// **'لصق يدوي'**
  String get pcSourcePaste;

  /// No description provided for @pcBankAppsToggle.
  ///
  /// In ar, this message translates to:
  /// **'إشعارات تطبيقات البنوك والمحافظ'**
  String get pcBankAppsToggle;

  /// No description provided for @pcBankAppsHint.
  ///
  /// In ar, this message translates to:
  /// **'كمان التقط إشعارات تطبيق البنك أو المحفظة (مش بس الرسائل). منحفظ بس الإشعارات اللي فيها مبلغ وكلمات دفع.'**
  String get pcBankAppsHint;

  /// No description provided for @pcApplePayTitle.
  ///
  /// In ar, this message translates to:
  /// **'عمليات Apple Pay تلقائياً'**
  String get pcApplePayTitle;

  /// No description provided for @pcApplePaySteps.
  ///
  /// In ar, this message translates to:
  /// **'بالاختصارات ← أتمتة جديدة ← «المعاملة» (iOS 17+)، اختر بطاقاتك ← «تشغيل فوراً»، وأضف إجراء «سجّل عملية Apple Pay» وخلّي المبلغ = «المبلغ» والتاجر = «التاجر».'**
  String get pcApplePaySteps;

  /// No description provided for @spentToday.
  ///
  /// In ar, this message translates to:
  /// **'اليوم {amount}'**
  String spentToday(Object amount);

  /// No description provided for @scJoinSignedOutTitle.
  ///
  /// In ar, this message translates to:
  /// **'سجّل دخولك أول'**
  String get scJoinSignedOutTitle;

  /// No description provided for @scCloudOffTitle.
  ///
  /// In ar, this message translates to:
  /// **'المشاركة متوقفة حالياً'**
  String get scCloudOffTitle;

  /// No description provided for @scCloudOffBody.
  ///
  /// In ar, this message translates to:
  /// **'الجمعيات المشتركة بتحتاج المزامنة السحابية، وهي متوقفة بهالنسخة. فيك تنظّم جمعيتك على جهازك وتشارك ملخّصها بالرسائل.'**
  String get scCloudOffBody;

  /// No description provided for @scOk.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get scOk;

  /// No description provided for @pcGuideTitle.
  ///
  /// In ar, this message translates to:
  /// **'إعداد الالتقاط على iPhone'**
  String get pcGuideTitle;

  /// No description provided for @pcGuideOpenShortcuts.
  ///
  /// In ar, this message translates to:
  /// **'افتح «الاختصارات»'**
  String get pcGuideOpenShortcuts;

  /// No description provided for @pcGuideOpenFailed.
  ///
  /// In ar, this message translates to:
  /// **'ما قدرنا نفتح «الاختصارات». افتحه من الشاشة الرئيسية.'**
  String get pcGuideOpenFailed;

  /// No description provided for @pcGuideFlowMessages.
  ///
  /// In ar, this message translates to:
  /// **'رسائل البنك'**
  String get pcGuideFlowMessages;

  /// No description provided for @pcGuideFlowApplePay.
  ///
  /// In ar, this message translates to:
  /// **'Apple Pay'**
  String get pcGuideFlowApplePay;

  /// No description provided for @pcGuideStepOf.
  ///
  /// In ar, this message translates to:
  /// **'الخطوة {current} من {total}'**
  String pcGuideStepOf(Object current, Object total);

  /// No description provided for @pcGuideBack.
  ///
  /// In ar, this message translates to:
  /// **'السابق'**
  String get pcGuideBack;

  /// No description provided for @pcGuideNext.
  ///
  /// In ar, this message translates to:
  /// **'التالي'**
  String get pcGuideNext;

  /// No description provided for @pcGuideDone.
  ///
  /// In ar, this message translates to:
  /// **'تمام، خلصت'**
  String get pcGuideDone;

  /// No description provided for @pcGuideCta.
  ///
  /// In ar, this message translates to:
  /// **'الدليل خطوة بخطوة'**
  String get pcGuideCta;

  /// No description provided for @pcGuideApplePayCta.
  ///
  /// In ar, this message translates to:
  /// **'دليل Apple Pay'**
  String get pcGuideApplePayCta;

  /// No description provided for @pcGuideApplePayShort.
  ///
  /// In ar, this message translates to:
  /// **'أي دفعة بـApple Pay بتنضاف لحالها، بالمبلغ واسم التاجر (iOS 17+).'**
  String get pcGuideApplePayShort;

  /// No description provided for @pcGuideOpenTitle.
  ///
  /// In ar, this message translates to:
  /// **'افتح تطبيق «الاختصارات»'**
  String get pcGuideOpenTitle;

  /// No description provided for @pcGuideOpenBody.
  ///
  /// In ar, this message translates to:
  /// **'تطبيق Apple الموجود أصلاً على جهازك. من تحت اختر تبويب «الأتمتة» (Automation). إذا مش لاقيه، نزّله مجاناً من App Store.'**
  String get pcGuideOpenBody;

  /// No description provided for @pcGuideNewTitle.
  ///
  /// In ar, this message translates to:
  /// **'اعمل أتمتة جديدة'**
  String get pcGuideNewTitle;

  /// No description provided for @pcGuideNewBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «+» فوق، أو زر «أتمتة جديدة» (New Automation) إذا كانت أول أتمتة إلك.'**
  String get pcGuideNewBody;

  /// No description provided for @pcGuideMsgTriggerTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر «الرسالة»'**
  String get pcGuideMsgTriggerTitle;

  /// No description provided for @pcGuideMsgTriggerBody.
  ///
  /// In ar, this message translates to:
  /// **'انزل بالقائمة لحد ما تلاقي «الرسالة» (Message) واضغط عليها.'**
  String get pcGuideMsgTriggerBody;

  /// No description provided for @pcGuideMsgContainsTitle.
  ///
  /// In ar, this message translates to:
  /// **'حدّد شو بتحتوي الرسالة'**
  String get pcGuideMsgContainsTitle;

  /// No description provided for @pcGuideMsgContainsBody.
  ///
  /// In ar, this message translates to:
  /// **'بـ«تحتوي الرسالة على» (Message Contains) اكتب كلمة بتطلع بكل رسائل بنكك: «JOD» إذا رسائله بالإنجليزي، أو «د.أ» إذا بالعربي. بعدين اضغط «التالي».\nبدك أكثر من كلمة؟ اعمل أتمتة لكل كلمة. لو رسالة وحدة شغّلت أتمتتين، ذمّتي بتتجاهل التكرار.'**
  String get pcGuideMsgContainsBody;

  /// No description provided for @pcGuideCopyKeyword.
  ///
  /// In ar, this message translates to:
  /// **'انسخ كلمة والصقها هناك:'**
  String get pcGuideCopyKeyword;

  /// No description provided for @pcGuideCopied.
  ///
  /// In ar, this message translates to:
  /// **'انسخت «{keyword}»'**
  String pcGuideCopied(Object keyword);

  /// No description provided for @pcGuideRunTitle.
  ///
  /// In ar, this message translates to:
  /// **'خلّيها تشتغل لحالها'**
  String get pcGuideRunTitle;

  /// No description provided for @pcGuideRunBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر «تشغيل فوراً» (Run Immediately)، وطفّي «إشعار عند التشغيل» (Notify When Run) إذا ما بدك إشعار كل مرة. بعدين «التالي».\nهالخيار بيحتاج iOS 17 أو أحدث.'**
  String get pcGuideRunBody;

  /// No description provided for @pcGuideMsgActionTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف إجراء «سجّل رسالة دفع»'**
  String get pcGuideMsgActionTitle;

  /// No description provided for @pcGuideMsgActionBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر «أتمتة فارغة جديدة» (New Blank Automation) ← «إضافة إجراء» (Add Action)، ابحث عن «Thimmah» واختر «سجّل رسالة دفع».'**
  String get pcGuideMsgActionBody;

  /// No description provided for @pcGuideMsgInputTitle.
  ///
  /// In ar, this message translates to:
  /// **'مرّر نص الرسالة لذمّتي'**
  String get pcGuideMsgInputTitle;

  /// No description provided for @pcGuideMsgInputBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط على كلمة «الرسالة» الزرقاء بالإجراء واختر «مُدخل الاختصار» (Shortcut Input). بعدين اضغط «تم» (Done) فوق.'**
  String get pcGuideMsgInputBody;

  /// No description provided for @pcGuideReadyTitle.
  ///
  /// In ar, this message translates to:
  /// **'جاهز!'**
  String get pcGuideReadyTitle;

  /// No description provided for @pcGuideMsgReadyBody.
  ///
  /// In ar, this message translates to:
  /// **'من هلق، أي رسالة من البنك فيها الكلمة رح توصل لصندوق «رسائل الدفع» لحالها، وإنت بس بتأكّدها لما تفتح ذمّتي. ما في شي بينسجّل بالمال قبل تأكيدك.'**
  String get pcGuideMsgReadyBody;

  /// No description provided for @pcGuidePayTriggerTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر «المعاملة»'**
  String get pcGuidePayTriggerTitle;

  /// No description provided for @pcGuidePayTriggerBody.
  ///
  /// In ar, this message translates to:
  /// **'انزل بالقائمة واختر «المعاملة» (Transaction). بتشتغل كل ما تدفع بـApple Pay من محفظة الآيفون.'**
  String get pcGuidePayTriggerBody;

  /// No description provided for @pcGuidePayCardsTitle.
  ///
  /// In ar, this message translates to:
  /// **'اختر بطاقاتك'**
  String get pcGuidePayCardsTitle;

  /// No description provided for @pcGuidePayCardsBody.
  ///
  /// In ar, this message translates to:
  /// **'من «البطاقة» (Card) اختر البطاقات اللي بدك تتبّعها، وخلّي الباقي «أي». بعدين «التالي».'**
  String get pcGuidePayCardsBody;

  /// No description provided for @pcGuidePayActionTitle.
  ///
  /// In ar, this message translates to:
  /// **'أضف إجراء «سجّل عملية Apple Pay»'**
  String get pcGuidePayActionTitle;

  /// No description provided for @pcGuidePayActionBody.
  ///
  /// In ar, this message translates to:
  /// **'اختر «أتمتة فارغة جديدة» (New Blank Automation) ← «إضافة إجراء» (Add Action)، ابحث عن «Thimmah» واختر «سجّل عملية Apple Pay».'**
  String get pcGuidePayActionBody;

  /// No description provided for @pcGuidePayInputTitle.
  ///
  /// In ar, this message translates to:
  /// **'عبّي المبلغ والتاجر'**
  String get pcGuidePayInputTitle;

  /// No description provided for @pcGuidePayInputBody.
  ///
  /// In ar, this message translates to:
  /// **'اضغط «المبلغ» ← «مُدخل الاختصار» (Shortcut Input) ← واختر «المبلغ» (Amount). وبنفس الطريقة «التاجر» ← «التاجر» (Merchant). بعدين «تم» (Done).'**
  String get pcGuidePayInputBody;

  /// No description provided for @pcGuidePayReadyBody.
  ///
  /// In ar, this message translates to:
  /// **'من هلق، كل دفعة بـApple Pay رح توصل لصندوق «رسائل الدفع» بالمبلغ واسم التاجر، وإنت بس بتأكّدها.'**
  String get pcGuidePayReadyBody;

  /// No description provided for @proAvailableWith.
  ///
  /// In ar, this message translates to:
  /// **'متاحة مع ذمّة برو'**
  String get proAvailableWith;

  /// No description provided for @proFeatureOff.
  ///
  /// In ar, this message translates to:
  /// **'هالميزة متوقفة حالياً'**
  String get proFeatureOff;

  /// No description provided for @proLearnMore.
  ///
  /// In ar, this message translates to:
  /// **'اعرف عن Pro'**
  String get proLearnMore;

  /// No description provided for @proWhatYouGet.
  ///
  /// In ar, this message translates to:
  /// **'شو بيعطيك Pro'**
  String get proWhatYouGet;

  /// No description provided for @proFreeStaysFree.
  ///
  /// In ar, this message translates to:
  /// **'المصاريف، الديون، الفواتير، الأقساط، الأهداف، والجمعيات بتضل مجانية. وبياناتك إلك، مشترك أو لا.'**
  String get proFreeStaysFree;

  /// No description provided for @proPerYear.
  ///
  /// In ar, this message translates to:
  /// **'بالسنة'**
  String get proPerYear;

  /// No description provided for @proPerMonth.
  ///
  /// In ar, this message translates to:
  /// **'بالشهر'**
  String get proPerMonth;

  /// No description provided for @proMonthlyEquivalent.
  ///
  /// In ar, this message translates to:
  /// **'يعني {price} بالشهر'**
  String proMonthlyEquivalent(Object price);

  /// No description provided for @proSave.
  ///
  /// In ar, this message translates to:
  /// **'وفّر {percent}%'**
  String proSave(Object percent);

  /// No description provided for @proTrialFree.
  ///
  /// In ar, this message translates to:
  /// **'أول {days} أيام مجاناً'**
  String proTrialFree(Object days);

  /// No description provided for @proStartTrial.
  ///
  /// In ar, this message translates to:
  /// **'جرّب {days} أيام مجاناً'**
  String proStartTrial(Object days);

  /// No description provided for @proTermsTrial.
  ///
  /// In ar, this message translates to:
  /// **'أول {days} أيام مجاناً، بعدها {price} {period}. بيتجدّد تلقائياً إلا لو ألغيت قبل الموعد بـ24 ساعة على الأقل. الإلغاء من إعدادات المتجر بأي وقت.'**
  String proTermsTrial(Object days, Object price, Object period);

  /// No description provided for @proTerms.
  ///
  /// In ar, this message translates to:
  /// **'{price} {period}. بيتجدّد تلقائياً إلا لو ألغيت قبل الموعد بـ24 ساعة على الأقل. الإلغاء من إعدادات المتجر بأي وقت.'**
  String proTerms(Object price, Object period);

  /// No description provided for @proTermsLink.
  ///
  /// In ar, this message translates to:
  /// **'شروط الاستخدام'**
  String get proTermsLink;

  /// No description provided for @proPrivacyLink.
  ///
  /// In ar, this message translates to:
  /// **'سياسة الخصوصية'**
  String get proPrivacyLink;

  /// No description provided for @pcPasteFree.
  ///
  /// In ar, this message translates to:
  /// **'الصق رسالة البنك (مجاناً)'**
  String get pcPasteFree;

  /// No description provided for @pcEmptyBodyFree.
  ///
  /// In ar, this message translates to:
  /// **'الصق أي رسالة من البنك ومنطلّعلك المبلغ والتاجر لتأكّدها.'**
  String get pcEmptyBodyFree;

  /// No description provided for @pfCloudSyncTitle.
  ///
  /// In ar, this message translates to:
  /// **'المزامنة السحابية'**
  String get pfCloudSyncTitle;

  /// No description provided for @pfCloudSyncDesc.
  ///
  /// In ar, this message translates to:
  /// **'عدّل من جهاز وشوف التعديل على باقي أجهزتك فوراً'**
  String get pfCloudSyncDesc;

  /// No description provided for @pfMultiDeviceTitle.
  ///
  /// In ar, this message translates to:
  /// **'تعدّد الأجهزة'**
  String get pfMultiDeviceTitle;

  /// No description provided for @pfMultiDeviceDesc.
  ///
  /// In ar, this message translates to:
  /// **'نفس بياناتك على الجوال والتابلت'**
  String get pfMultiDeviceDesc;

  /// No description provided for @pfAdvancedReportsTitle.
  ///
  /// In ar, this message translates to:
  /// **'التقارير المتقدمة'**
  String get pfAdvancedReportsTitle;

  /// No description provided for @pfAdvancedReportsDesc.
  ///
  /// In ar, this message translates to:
  /// **'تقارير شهرية وسنوية تبيّن وين راحت مصاريفك'**
  String get pfAdvancedReportsDesc;

  /// No description provided for @pfPdfExportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقارير PDF'**
  String get pfPdfExportTitle;

  /// No description provided for @pfPdfExportDesc.
  ///
  /// In ar, this message translates to:
  /// **'صدّر كشف ذممك بملف مرتب جاهز للمشاركة'**
  String get pfPdfExportDesc;

  /// No description provided for @pfCsvExportTitle.
  ///
  /// In ar, this message translates to:
  /// **'تصدير CSV و Excel'**
  String get pfCsvExportTitle;

  /// No description provided for @pfCsvExportDesc.
  ///
  /// In ar, this message translates to:
  /// **'افتح بياناتك بأي برنامج جداول'**
  String get pfCsvExportDesc;

  /// No description provided for @pfAdvancedFiltersTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوسوم والفلاتر المتقدمة'**
  String get pfAdvancedFiltersTitle;

  /// No description provided for @pfAdvancedFiltersDesc.
  ///
  /// In ar, this message translates to:
  /// **'صنّف ذممك بوسوم وابحث فيها بدقة'**
  String get pfAdvancedFiltersDesc;

  /// No description provided for @pfDebtPlannerTitle.
  ///
  /// In ar, this message translates to:
  /// **'خطة سداد الديون'**
  String get pfDebtPlannerTitle;

  /// No description provided for @pfDebtPlannerDesc.
  ///
  /// In ar, this message translates to:
  /// **'رتّب سداد ديونك واعرف كم شهر يلزمك تتخلّص منها'**
  String get pfDebtPlannerDesc;

  /// No description provided for @pfForecastingTitle.
  ///
  /// In ar, this message translates to:
  /// **'توقّع التدفق النقدي'**
  String get pfForecastingTitle;

  /// No description provided for @pfForecastingDesc.
  ///
  /// In ar, this message translates to:
  /// **'شوف رصيدك المتوقَّع قدّام بناءً على التزاماتك المعروفة'**
  String get pfForecastingDesc;

  /// No description provided for @pfNetWorthHistoryTitle.
  ///
  /// In ar, this message translates to:
  /// **'اتجاه صافي المركز'**
  String get pfNetWorthHistoryTitle;

  /// No description provided for @pfNetWorthHistoryDesc.
  ///
  /// In ar, this message translates to:
  /// **'تابع تطوّر صافي مركزك المالي شهراً بعد شهر'**
  String get pfNetWorthHistoryDesc;

  /// No description provided for @pfSharedThimmahTitle.
  ///
  /// In ar, this message translates to:
  /// **'الذمّة المشتركة'**
  String get pfSharedThimmahTitle;

  /// No description provided for @pfSharedThimmahDesc.
  ///
  /// In ar, this message translates to:
  /// **'دَين مشترك بينك وبين شخص ثاني، بتشوفوا تعديلاته سوا'**
  String get pfSharedThimmahDesc;

  /// No description provided for @pfReceiptCaptureTitle.
  ///
  /// In ar, this message translates to:
  /// **'مسح الفواتير'**
  String get pfReceiptCaptureTitle;

  /// No description provided for @pfReceiptCaptureDesc.
  ///
  /// In ar, this message translates to:
  /// **'صوّر فاتورتك وخلّي التطبيق يقرأ التاجر والمبلغ والتاريخ تلقائياً'**
  String get pfReceiptCaptureDesc;

  /// No description provided for @pfAutoCaptureTitle.
  ///
  /// In ar, this message translates to:
  /// **'الالتقاط التلقائي'**
  String get pfAutoCaptureTitle;

  /// No description provided for @pfAutoCaptureDesc.
  ///
  /// In ar, this message translates to:
  /// **'رسائل البنك وApple Pay بتوصل لذمّتي جاهزة، وإنت بس بتأكّد'**
  String get pfAutoCaptureDesc;

  /// No description provided for @purchasePending.
  ///
  /// In ar, this message translates to:
  /// **'الدفعة قيد الموافقة. رح يتفعّل اشتراكك لحاله لما تكتمل.'**
  String get purchasePending;

  /// No description provided for @pfNoAdsTitle.
  ///
  /// In ar, this message translates to:
  /// **'بدون إعلانات'**
  String get pfNoAdsTitle;

  /// No description provided for @pfNoAdsDesc.
  ///
  /// In ar, this message translates to:
  /// **'استعمل ذمّة بلا أي إعلان'**
  String get pfNoAdsDesc;

  /// No description provided for @adPrivacyOptions.
  ///
  /// In ar, this message translates to:
  /// **'خيارات خصوصية الإعلانات'**
  String get adPrivacyOptions;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
