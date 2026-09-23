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

  @override
  String get money => 'المال';

  @override
  String get moneySubtitle => 'كل أموالك في مكان واحد';

  @override
  String get exportTransactions => 'تصدير العمليات';

  @override
  String get exportPdf => 'تصدير PDF';

  @override
  String get exportCsv => 'تصدير CSV';

  @override
  String get totalBalance => 'الرصيد الكلي';

  @override
  String get manageDebtsAndPeople => 'إدارة الديون والأشخاص';

  @override
  String get categories => 'التصنيفات';

  @override
  String get templates => 'القوالب';

  @override
  String get recurringTransactions => 'المتكررة';

  @override
  String get expensesTab => 'المصروفات';

  @override
  String get incomeTab => 'الدخل';

  @override
  String get accountsTab => 'الحسابات';

  @override
  String get addExpense => 'إضافة مصروف';

  @override
  String get addIncome => 'إضافة دخل';

  @override
  String get searchByNote => 'ابحث بالملاحظة...';

  @override
  String get sort => 'ترتيب';

  @override
  String get sortNewestFirst => 'الأحدث أولاً';

  @override
  String get sortOldestFirst => 'الأقدم أولاً';

  @override
  String get sortAmountDesc => 'الأعلى مبلغاً';

  @override
  String get sortAmountAsc => 'الأقل مبلغاً';

  @override
  String get expenseFallbackLabel => 'مصروف';

  @override
  String get incomeFallbackLabel => 'دخل';

  @override
  String get noMatchingTransactions => 'لا توجد عمليات مطابقة';

  @override
  String get addAccount => 'أضف حساباً';

  @override
  String get reconcileAccount => 'تسوية الحساب';

  @override
  String get exportAccountStatement => 'تصدير كشف الحساب';

  @override
  String get addFirstAccount => 'أضف حسابك الأول';

  @override
  String templateAdded(Object name) {
    return 'أُضيفت $name';
  }

  @override
  String reconcileTitle(Object name) {
    return 'تسوية $name';
  }

  @override
  String recordedBalance(Object amount) {
    return 'الرصيد المسجَّل: $amount';
  }

  @override
  String get actualBalance => 'الرصيد الفعلي';

  @override
  String get accountAlreadyBalanced => 'الحساب متوازن أصلاً — لا حاجة لتسوية.';

  @override
  String reconcileIncomePreview(Object amount) {
    return 'رح تُنشأ عملية دخل تصحيحية بقيمة $amount';
  }

  @override
  String reconcileExpensePreview(Object amount) {
    return 'رح تُنشأ عملية مصروف تصحيحية بقيمة $amount';
  }

  @override
  String get reconcileAction => 'تسوية';

  @override
  String get enterValidBalance => 'أدخل رصيداً صالحاً';

  @override
  String get accountName => 'اسم الحساب';

  @override
  String get save => 'حفظ';

  @override
  String get noCategory => 'بلا تصنيف';

  @override
  String get category => 'التصنيف';

  @override
  String get suggestedCategoryHint =>
      'مقترح بناءً على عمليات سابقة بنفس الملاحظة';

  @override
  String get transactionSaveFailed => 'تعذر حفظ العملية';

  @override
  String get registeredAccountFallback => 'حساب مسجل';

  @override
  String get biometricLockOn => 'قفل التطبيق ببصمة/وجه';

  @override
  String get biometricLockUnavailable =>
      'قفل التطبيق (لا يوجد بصمة مسجَّلة على الجهاز)';

  @override
  String get auditHistory => 'سجل التدقيق';

  @override
  String get auditHistorySubtitle => 'كل تعديل على بياناتك بترتيب زمني';

  @override
  String get registeredAccount => 'الحساب المسجّل';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get loginHint => 'احفظ بياناتك على حسابك';

  @override
  String get deleteAccountPermanently => 'حذف الحساب نهائياً';

  @override
  String get deleteAccountHint => 'يحذف كل بياناتك من التطبيق ويسجّل خروجك';

  @override
  String get deleteAccountTitle => 'حذف الحساب';

  @override
  String get deleteAccountWarning =>
      'رح تنحذف كل بياناتك والأشخاص والديون والمعاملات المرتبطة فيها نهائياً، وبعدها رح يتم تسجيل خروجك.\n\nما في طريقة تستعيدهم بعدها. لو بدك تحتفظ بنسخة، أطلع نسخة احتياطية أول من الإعدادات ← النسخ الاحتياطي.';

  @override
  String get continueAction => 'متابعة';

  @override
  String get finalConfirmationTitle => 'تأكيد أخير';

  @override
  String get typeDeleteToConfirm => 'اكتب كلمة «حذف» للتأكيد:';

  @override
  String get deleteConfirmationWord => 'حذف';

  @override
  String get deleteForever => 'احذف نهائياً';

  @override
  String get deletingAccount => 'جاري حذف الحساب…';

  @override
  String get accountDeleted => 'انحذفت بياناتك وتم تسجيل الخروج';

  @override
  String get accountDeleteFailed => 'تعذر حذف الحساب، حاول مرة أخرى';

  @override
  String exportedAtLabel(Object date) {
    return 'تاريخ التصدير: $date';
  }

  @override
  String peopleCountLabel(Object count) {
    return 'الأشخاص: $count';
  }

  @override
  String debtTransactionsCountLabel(Object count) {
    return 'معاملات الديون: $count';
  }

  @override
  String accountsCountLabel(Object count) {
    return 'الحسابات: $count';
  }

  @override
  String financeTransactionsCountLabel(Object count) {
    return 'العمليات المالية: $count';
  }

  @override
  String get plans => 'الخطط';

  @override
  String get plansSubtitle => 'خطط لالتزاماتك وأهدافك';

  @override
  String get financialCalendar => 'التقويم المالي';

  @override
  String get billsTab => 'الفواتير';

  @override
  String get subscriptionsTab => 'الاشتراكات';

  @override
  String get budgetsTab => 'الميزانيات';

  @override
  String get goalsTab => 'الأهداف';

  @override
  String get addBill => 'إضافة فاتورة';

  @override
  String get searchByBillName => 'ابحث باسم الفاتورة...';

  @override
  String get billStatusAll => 'الكل';

  @override
  String get billStatusUnpaid => 'غير مدفوعة';

  @override
  String get billStatusOverdue => 'متأخرة';

  @override
  String get billStatusPaid => 'مدفوعة';

  @override
  String billDueDateLabel(Object date) {
    return 'موعد التسديد: $date';
  }

  @override
  String get deleteBillTooltip => 'حذف الفاتورة';

  @override
  String get noMatchingBills => 'لا توجد فواتير مطابقة';

  @override
  String get tryChangingSearchOrFilter => 'جرّب تغيير البحث أو الفلتر.';

  @override
  String get addSubscription => 'إضافة اشتراك';

  @override
  String get searchBySubscriptionName => 'ابحث باسم الاشتراك...';

  @override
  String get subscriptionStatusAll => 'الكل';

  @override
  String get subscriptionStatusActive => 'نشطة';

  @override
  String get subscriptionStatusInactive => 'موقوفة';

  @override
  String nextPaymentLabel(Object date) {
    return 'القادم: $date';
  }

  @override
  String get deleteSubscriptionTooltip => 'حذف الاشتراك';

  @override
  String get noMatchingSubscriptions => 'لا توجد اشتراكات مطابقة';

  @override
  String get addBudget => 'إضافة ميزانية';

  @override
  String get noBudgetsYet => 'لا توجد ميزانيات بعد';

  @override
  String get addBudgetHint => 'أضف ميزانية لتصنيف لمتابعة إنفاقك الشهري عليه.';

  @override
  String get addGoal => 'إضافة هدف';

  @override
  String get editBudgetTooltip => 'تعديل الميزانية';

  @override
  String get deleteBudgetTooltip => 'حذف الميزانية';

  @override
  String spentOfBudget(Object budget, Object spent) {
    return '$spent من $budget';
  }

  @override
  String overBudgetBy(Object amount) {
    return 'تجاوزت الميزانية بمقدار $amount';
  }

  @override
  String budgetRemaining(Object amount) {
    return 'المتبقي: $amount';
  }

  @override
  String get completeGoalAction => 'إكمال';

  @override
  String goalRemaining(Object amount) {
    return 'المتبقي: $amount';
  }

  @override
  String get deleteGoalAction => 'حذف الهدف';

  @override
  String get budgetDeleteFailed => 'تعذر حذف الميزانية';

  @override
  String get billDeleteFailed => 'تعذر حذف الفاتورة';

  @override
  String get subscriptionDeleteFailed => 'تعذر حذف الاشتراك';

  @override
  String get goalDeleteFailed => 'تعذر حذف الهدف';

  @override
  String get goalCompleteFailed => 'تعذر إكمال الهدف';

  @override
  String get addAccountFirst => 'أضف حساباً أولاً';

  @override
  String get addBillTitle => 'إضافة فاتورة';

  @override
  String get editBillTitle => 'تعديل الفاتورة';

  @override
  String get nameLabel => 'الاسم';

  @override
  String get billPaidToggle => 'تم التسديد';

  @override
  String get enableReminderToggle => 'تفعيل التذكير';

  @override
  String get chooseReminderTime => 'اختيار وقت التذكير';

  @override
  String get enterAmountGreaterThanZero => 'أدخل مبلغاً أكبر من صفر';

  @override
  String get chooseReminderTimeValidation => 'اختر وقت التذكير';

  @override
  String get monthlyAmount => 'المبلغ الشهري';

  @override
  String get subscriptionSaveFailed => 'تعذر حفظ الاشتراك';

  @override
  String get targetAmount => 'المبلغ المستهدف';

  @override
  String get goalSaveFailed => 'تعذر حفظ الهدف';

  @override
  String get categoryLabel => 'التصنيف';

  @override
  String get enterCategoryName => 'أدخل اسم التصنيف';

  @override
  String get budgetSaveFailed => 'تعذر حفظ الميزانية';

  @override
  String get editBudgetTitle => 'تعديل الميزانية';

  @override
  String get budgetUpdateFailed => 'تعذر تعديل الميزانية';

  @override
  String get noUpcomingCommitments => 'لا توجد التزامات مالية قادمة حالياً.';

  @override
  String get overdueBadge => 'متأخر';

  @override
  String get todayBadge => 'اليوم';

  @override
  String get billLabel => 'فاتورة';

  @override
  String get subscriptionLabel => 'اشتراك';

  @override
  String get debtDueLabel => 'موعد استحقاق دَين';

  @override
  String get guestReminderTitle => 'بياناتك محفوظة على هذا الجهاز فقط';

  @override
  String get guestReminderBody =>
      'سجّل دخولك لحفظ معلوماتك وديونك بأمان، والوصول إلها من أي جهاز.';

  @override
  String get guestReminderAction => 'تسجيل الدخول';

  @override
  String get splashTagline => 'اعرف مين إلك ومين عليك';

  @override
  String get sectionAccount => 'الحساب';

  @override
  String get sectionBusiness => 'المنشأة';

  @override
  String get sectionSecurity => 'الأمان والخصوصية';

  @override
  String get sectionData => 'البيانات';

  @override
  String get sectionFeatures => 'الميزات';

  @override
  String get sectionAppearance => 'المظهر';

  @override
  String get sectionDangerZone => 'منطقة الخطر';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get profileHint => 'اسمك وصورتك ومعلوماتك';

  @override
  String get remindersHint => 'مواعيد التنبيه قبل الاستحقاق';

  @override
  String get hideAmountsHint => 'إخفاء كل المبالغ فوراً عن أي نظرة عابرة';

  @override
  String get biometricLockTitle => 'القفل بالبصمة';

  @override
  String get backupHint => 'تصدير نسخة كاملة أو استيرادها';

  @override
  String get guestAccountTitle => 'تتصفّح كضيف';

  @override
  String get switchToBusinessTitle => 'التحويل إلى حساب منشأة';

  @override
  String get switchToIndividualTitle => 'التحويل إلى حساب فردي';

  @override
  String get switchAccountModeHint =>
      'بياناتك بالوضع الآخر تبقى محفوظة — التبديل لا يحذف شيئاً.';

  @override
  String get sharedDebtTitle => 'الذمّة المشتركة';

  @override
  String get sharedDebtHint => 'دَيون مشتركة بينك وبين أشخاص آخرين';

  @override
  String get storageLocationTitle => 'مكان حفظ بياناتك';

  @override
  String get storageLocationHint =>
      'اختر إذا بدك بياناتك تتزامن مع حسابك وتظهر على أي جهاز تسجّل دخولك فيه، أو تبقى محلية على هذا الجهاز بس.';

  @override
  String get storageCloudUnavailable =>
      'المزامنة السحابية غير متاحة حالياً على هذا الإصدار.';

  @override
  String get storageSyncTitle => 'مزامنة مع حسابي';

  @override
  String get storageSyncHint =>
      'بياناتك تُحفظ وتُقرأ من حسابك السحابي — نفسها على أي جهاز.';

  @override
  String get storageLocalTitle => 'محلي فقط على هذا الجهاز';

  @override
  String get storageLocalHint =>
      'بياناتك تبقى على هذا الجهاز بس، حتى لو حسابك مسجّل دخوله.';

  @override
  String get storageSyncing => 'جاري المزامنة...';

  @override
  String get storageSyncNow => 'مزامنة الآن';

  @override
  String get storageSyncSuccess => 'تمت المزامنة بنجاح';

  @override
  String storageSyncFailed(String error) {
    return 'تعذّرت المزامنة، حاول مرة أخرى ($error)';
  }

  @override
  String get welcomeFirstRun => 'أهلاً بك';

  @override
  String greetingNamed(String name) {
    return 'مرحباً $name 👋';
  }

  @override
  String get notificationsTooltip => 'الإشعارات';

  @override
  String get startHere => 'ابدأ من هنا';

  @override
  String get startHereHint => 'خطوتان، أقل من دقيقة.';

  @override
  String get addFirstPerson => 'أضف أول شخص';

  @override
  String get addFirstPersonHint => 'سجّل سلفة أو ديناً بينك وبين أحدهم.';

  @override
  String get addAccountHint => 'نقداً أو بنكياً، لتتبّع الدخل والمصاريف.';

  @override
  String get amountsHiddenHint => 'المبالغ مخفيّة — اضغط العين لإظهارها.';

  @override
  String get netPositionFirstRunHint =>
      'سيمتلئ هذا الرقم بمجرد أن تضيف أول شخص أو أول حساب.';

  @override
  String auditPersonCreated(String name) {
    return 'إضافة شخص: $name';
  }

  @override
  String auditPersonRenamed(String from, String to) {
    return 'تعديل اسم شخص: $from ← $to';
  }

  @override
  String auditPersonDeleted(String name) {
    return 'حذف شخص: $name';
  }

  @override
  String auditDebtCreated(String name, String direction) {
    return 'دَين جديد $direction: $name';
  }

  @override
  String auditPaymentRecorded(String name) {
    return 'دفعة: $name';
  }

  @override
  String auditDebtSettled(String name) {
    return 'تسوية كاملة: $name';
  }

  @override
  String auditAccountCreated(String name) {
    return 'إضافة حساب: $name';
  }

  @override
  String auditTransactionCreated(String type, String amount) {
    return 'عملية $type: $amount';
  }

  @override
  String auditTransactionUpdated(String from, String to) {
    return 'تعديل عملية: $from ← $to';
  }

  @override
  String auditTransactionDeleted(String amount) {
    return 'حذف عملية: $amount';
  }

  @override
  String auditRecurringCreated(String name) {
    return 'قاعدة تكرار جديدة: $name';
  }

  @override
  String auditRecurringDeleted(String name) {
    return 'حذف قاعدة تكرار: $name';
  }

  @override
  String get receiptArchive => 'أرشيف الفواتير';

  @override
  String get captureReceipt => 'تصوير فاتورة';

  @override
  String get monthlyBurden => 'العبء الشهري';

  @override
  String get yearlyBurden => 'العبء السنوي';

  @override
  String get repaymentPlanTooltip => 'خطة سداد الديون';

  @override
  String get exportTooltip => 'تصدير';

  @override
  String get shareDebtTooltip => 'شارك هذا الدَّين';

  @override
  String get loadFailed => 'تعذر تحميل البيانات';

  @override
  String get currencySuffix => 'د.أ';

  @override
  String get personNameHint => 'مثال: أحمد';

  @override
  String get initialsHint => 'الحرفان الأولان من الاسم';

  @override
  String get auditHistoryEmpty =>
      'لا يوجد سجل تدقيق بعد — بيظهر هون كل تعديل على بياناتك.';

  @override
  String get today => 'اليوم';

  @override
  String get yesterday => 'أمس';

  @override
  String get unknownDate => 'غير معروف';

  @override
  String get txTypeIncome => 'دخل';

  @override
  String get txTypeExpense => 'مصروف';

  @override
  String get txTypeTransfer => 'تحويل';

  @override
  String get txTypeDebt => 'دَين';

  @override
  String get txTypePayment => 'دفعة';

  @override
  String get directionOwedToMe => 'له';

  @override
  String get directionOwedByMe => 'عليه';

  @override
  String get thisMonth => 'هذا الشهر';

  @override
  String get income => 'الدخل';

  @override
  String get expenses => 'المصروفات';

  @override
  String get netFlow => 'الصافي';

  @override
  String get aboutSection => 'حول التطبيق';

  @override
  String get aboutVersion => 'النسخة';

  @override
  String get aboutDeveloper => 'تطوير';

  @override
  String aboutCopyright(String year, String developer) {
    return '© $year $developer — كل الحقوق محفوظة.';
  }

  @override
  String developedBy(String developer) {
    return 'تطوير $developer';
  }

  @override
  String get platformCash => 'النقد';

  @override
  String get platformPeople => 'الأشخاص';

  @override
  String get platformPlans => 'الخطط';

  @override
  String get platformInvoices => 'الفواتير';

  @override
  String get platformSavings => 'التوفير';

  @override
  String get platformTransfers => 'التحويلات';

  @override
  String get platformBudget => 'الميزانية';

  @override
  String get platformSubscriptions => 'الاشتراكات';

  @override
  String get platformWallet => 'المحفظة';

  @override
  String get platformReports => 'التقارير';

  @override
  String get platformDebts => 'الديون';

  @override
  String get platformGoals => 'الأهداف';

  @override
  String get platformReceipts => 'الإيصالات';

  @override
  String get platformReminders => 'التذكيرات';

  @override
  String get platformAccounts => 'الحسابات';

  @override
  String get onbNext => 'التالي';

  @override
  String get onbStart => 'ابدأ الآن';

  @override
  String get onbHeadline1 => 'كل ما لك وما عليك، في رقم واحد.';

  @override
  String get onbPeopleTitle => 'الأشخاص';

  @override
  String get onbPeopleBody => 'تابع مين إلك عنده ومين إلك عليه، بالتفصيل.';

  @override
  String get onbMoneyTitle => 'المال';

  @override
  String get onbMoneyBody => 'مصروفاتك، دخلك، وحساباتك بمكان واحد.';

  @override
  String get onbPlansTitle => 'الخطط';

  @override
  String get onbPlansBody =>
      'فواتير، اشتراكات، ميزانيات، وأهداف — كلها مجدولة.';

  @override
  String get onbHeadline2 => 'الديون بين الناس\nلها دفتر خاص.';

  @override
  String get onbBody2 =>
      'سلفة لصديق، حصّة إيجار، قرض من الأهل — كلها تُسجَّل باسم الشخص، لا كمصروف عابر.';

  @override
  String get onbRemindersTitle => 'تذكيرات';

  @override
  String get onbRemindersBody => 'تذكيرات قبل موعد الاستحقاق، لك ولهم.';

  @override
  String get onbFullLogTitle => 'تسجيل كامل';

  @override
  String get onbFullLogBody => 'كل دفعة تُسجَّل، حتى تصل التسوية الكاملة.';

  @override
  String get onbSampleName1 => 'رامي مقدادي';

  @override
  String get onbSampleOwesYou => 'يدين لك';

  @override
  String get onbSampleName2 => 'لينا خوري';

  @override
  String get onbSampleYouOwe => 'تدين لها';

  @override
  String get onbHeadline3 => 'بياناتك\nتبقى عندك.';

  @override
  String get onbBody3 =>
      'ذمّة تعمل كاملة بدون حساب. تسجيل الدخول اختياري، وفائدته الوحيدة هي المزامنة بين أجهزتك.';

  @override
  String get onbPrivacy1 => 'كل شيء محفوظ على الجهاز أولاً.';

  @override
  String get onbPrivacy2 => 'قفل بالبصمة، وإخفاء فوري لكل المبالغ.';

  @override
  String get onbPrivacy3 => 'تصدير نسخة كاملة في أي وقت.';

  @override
  String get onbCashInAccounts => 'النقد في حساباتك';

  @override
  String get onbPlusOwedToYou => '+ ما لك عند الناس';

  @override
  String get onbMinusYouOwe => '− ما عليك للناس';

  @override
  String get onbNetPosition => 'صافي الموقف';

  @override
  String get onbStepOneOfThree => 'الخطوة 1 من 3';

  @override
  String get onbHowWillYouUse => 'كيف ستستخدم ذمّة؟';

  @override
  String get onbChangeLater => 'يمكنك تغيير هذا لاحقاً من الإعدادات.';

  @override
  String get onbIndividualTitle => 'حساب فردي';

  @override
  String get onbIndividualBody =>
      'لتتبّع مصاريفك، والديون بينك وبين من تعرف — سلفة، حصّة إيجار، قرض.';

  @override
  String get onbTagPeople => 'الناس';

  @override
  String get onbTagExpenses => 'المصاريف';

  @override
  String get onbTagBudgets => 'الميزانيات';

  @override
  String get onbBusinessTitle => 'حساب منشأة';

  @override
  String get onbBusinessBody =>
      'لإدارة ذمم العملاء والموردين، والفواتير الضريبية، وفريق العمل.';

  @override
  String get onbTagCustomers => 'العملاء والموردون';

  @override
  String get onbTagTaxInvoices => 'فواتير ضريبية';

  @override
  String get onbTagTeam => 'فريق وصلاحيات';

  @override
  String get onbContinue => 'متابعة';

  @override
  String get insightsTitle => 'الرؤى';

  @override
  String get insightsSubtitle => 'افهم اتجاه أموالك';

  @override
  String get cashFlowForecast => 'توقّع التدفق النقدي';

  @override
  String get monthlyReport => 'التقرير الشهري';

  @override
  String get insightsLoadFailed => 'تعذر تحميل الرؤى';

  @override
  String get netPositionTrend => 'اتجاه صافي المركز';

  @override
  String lastNMonths(String count) {
    return 'آخر $count أشهر';
  }

  @override
  String get expensesByCategory => 'المصروفات حسب التصنيف';

  @override
  String get subscriptionBurden => 'عبء الاشتراكات';

  @override
  String monthlyYearlyCost(String monthly, String yearly) {
    return '$monthly شهرياً • $yearly سنوياً';
  }

  @override
  String get upcomingBillsTitle => 'لديك فواتير قادمة';

  @override
  String get upcomingBillsBody => 'راجع التزاماتك قبل موعدها.';

  @override
  String monthlySubsTitle(String amount) {
    return 'اشتراكاتك الشهرية $amount';
  }

  @override
  String get monthlySubsBody => 'تابع الالتزامات المتكررة.';

  @override
  String get insightsEmptyHint => 'أضف دخلاً أو مصروفاً حتى تظهر رؤى مفيدة.';

  @override
  String get financialHealth => 'الصحة المالية';

  @override
  String get healthGood => 'جيدة';

  @override
  String get healthNeedsAttention => 'تحتاج انتباهاً';

  @override
  String get healthDisclaimer =>
      'مؤشر تقريبي مبني على دخلك ومصروفاتك والتزاماتك القادمة ووضع ديونك والتزامك بميزانياتك وأهدافك — وليس تقييماً موضوعياً لوضعك المالي.';

  @override
  String get sharedDebts => 'الدَّيون المشتركة';

  @override
  String get sharedDebtNeedsAuth =>
      'الدَّين المشترك يحتاج تسجيل دخول ومزامنة سحابية فعّالة.';

  @override
  String get incomingInvites => 'دعوات واردة';

  @override
  String get yourSharedDebts => 'دَيونك المشتركة';

  @override
  String get noSharedDebtsYet =>
      'ما في دَيون مشتركة بعد. شارك دَيناً من تفاصيل أي شخص بقائمة ذمّتك.';

  @override
  String get shareDebtInvite => 'دعوة لمشاركة دَين';

  @override
  String inviteFrom(String name) {
    return 'دعوة من $name';
  }

  @override
  String get sharedDebtScopeNote =>
      'رح تُشارَك بس بيانات هذا الدَّين وسجل دفعاته — باقي بياناتك المالية تضل خاصة.';

  @override
  String get decline => 'رفض';

  @override
  String get accept => 'قبول';

  @override
  String get acceptInviteFailed => 'تعذر قبول الدعوة، حاول مرة أخرى';

  @override
  String get awaitingInviteAcceptance => 'بانتظار قبول الدعوة';

  @override
  String remainingAmount(String amount) {
    return 'المتبقي: $amount';
  }

  @override
  String get notifications => 'الإشعارات';

  @override
  String get noNotificationsYet =>
      'ما في إشعارات بعد. أي دعوة دَين مشترك بتوصلك أو بترد عليها بتظهر هون.';

  @override
  String notifInviteReceived(String suffix) {
    return 'دعوة لمشاركة دَين$suffix';
  }

  @override
  String notifInviteAccepted(String suffix) {
    return 'قُبلت دعوتك لمشاركة الدَّين$suffix';
  }

  @override
  String notifInviteDeclined(String suffix) {
    return 'رُفضت دعوتك لمشاركة الدَّين$suffix';
  }

  @override
  String get authTagline => 'سجّل دخولك لحفظ بياناتك';

  @override
  String get continueWithGoogle => 'المتابعة باستخدام Google';

  @override
  String get continueWithApple => 'المتابعة باستخدام Apple';

  @override
  String get continueWithoutAccount => 'المتابعة بدون حساب';

  @override
  String get guestDataNote =>
      'بياناتك تبقى محفوظة على هذا الجهاز فقط إلى أن تسجّل دخولك';

  @override
  String get companyProfile => 'بيانات المنشأة';

  @override
  String get addTaxId => 'أضف الرقم الضريبي';

  @override
  String taxIdLabel(String id) {
    return 'الرقم الضريبي: $id';
  }

  @override
  String get teamAndPermissions => 'الفريق والصلاحيات';

  @override
  String get taxAndCurrency => 'الضريبة والعملة';

  @override
  String get invoiceNumbering => 'ترقيم الفواتير وقالبها';

  @override
  String get switchModeKeepsData =>
      'تبقى بيانات المنشأة محفوظة — يمكنك التحويل مرة أخرى في أي وقت بلا فقدان أي شيء.';

  @override
  String get switchAction => 'تحويل';

  @override
  String deleteCountsWarning(String people, String transactions) {
    return 'سيُحذف $people شخصاً و$transactions حركة ولا يمكن التراجع.';
  }

  @override
  String get searchByMerchant => 'ابحث باسم التاجر';

  @override
  String get captureAction => 'تصوير';

  @override
  String get receiptsLoadFailed => 'تعذّر تحميل الفواتير';

  @override
  String get unlinkedFilter => 'غير مربوطة';

  @override
  String receiptsThisMonth(String count) {
    return '$count فاتورة هذا الشهر';
  }

  @override
  String get noReceiptsYet => 'لا توجد فواتير مصوّرة بعد';

  @override
  String get noReceiptsHint => 'صوّر فاتورتك الأولى وخلّي التطبيق يقرأها لك.';

  @override
  String get proTitle => 'ذمّتي Pro';

  @override
  String get proBrand => 'ذمّة برو';

  @override
  String get subsUnavailable =>
      'الاشتراكات غير متاحة حالياً. تأكد من إعداد RevenueCat وإعادة بناء التطبيق.';

  @override
  String get subActivated => 'تم تفعيل اشتراكك، شكراً لك';

  @override
  String get purchaseFailed => 'تعذّر إتمام العملية، حاول مرة أخرى';

  @override
  String get subRestored => 'تمت استعادة اشتراكك';

  @override
  String get noPriorSub => 'ما لقينا اشتراكاً سابقاً على هذا الحساب';

  @override
  String get proTagline => 'بياناتك محفوظة ومتزامنة على كل أجهزتك';

  @override
  String get subscribeNow => 'اشترك الآن';

  @override
  String get restorePurchases => 'استعادة المشتريات';

  @override
  String get renewalCancelled =>
      'ألغيت التجديد. اشتراكك بيضل شغّال لنهاية المدة، وبياناتك بتضل محفوظة بعدها.';

  @override
  String get manageSubscription => 'إدارة الاشتراك';

  @override
  String get manageSubHint => 'تشمل تغيير الخطة، والإلغاء، وتواصل الدعم';

  @override
  String get planLifetime => 'مدى الحياة';

  @override
  String get planYearly => 'الخطة السنوية';

  @override
  String get planMonthly => 'الخطة الشهرية';

  @override
  String get planPro => 'خطة Pro';

  @override
  String get statusTrial => 'تجريبي';

  @override
  String get statusActive => 'نشط';

  @override
  String get statusCancelled => 'ملغى';

  @override
  String get renewsOn => 'يتجدد في';

  @override
  String get yourUsage => 'استخدامك';

  @override
  String get invoicesThisMonth => 'فاتورة هذا الشهر';

  @override
  String get totalArchivedInvoices => 'إجمالي الفواتير المؤرشفة';

  @override
  String get invoiceHistory => 'سجلّ الفواتير';

  @override
  String get receivablesTitle => 'الذمم';

  @override
  String get customersAndSuppliers => 'العملاء والموردون';

  @override
  String get agingReport => 'تقرير الذمم';

  @override
  String get customersTab => 'العملاء';

  @override
  String get suppliersTab => 'الموردون';

  @override
  String get searchByName => 'ابحث بالاسم';

  @override
  String get filterOverdue => 'متأخرة';

  @override
  String get filterSettledF => 'مُسوّاة';

  @override
  String get noCustomersYet => 'لا يوجد عملاء بعد';

  @override
  String get noSuppliersYet => 'لا يوجد موردون بعد';

  @override
  String get noInvoicesYet => 'لا توجد فواتير بعد';

  @override
  String invCountOverdue(String count, String days) {
    return '$count فاتورة • متأخرة $days يوماً';
  }

  @override
  String invCountSettled(String count) {
    return '$count فاتورة • مُسوّى';
  }

  @override
  String invCountDue(String count, String date) {
    return '$count فاتورة • يستحق $date';
  }

  @override
  String invCount(String count) {
    return '$count فاتورة';
  }

  @override
  String get invoicesTitle => 'الفواتير';

  @override
  String get allCompanyInvoices => 'كل فواتير المنشأة';

  @override
  String get filterDrafts => 'مسودات';

  @override
  String get filterOpen => 'مفتوحة';

  @override
  String get filterPaid => 'مسدَّدة';

  @override
  String get noInvoicesForFilter => 'لا توجد فواتير بهذا الفلتر';

  @override
  String get statusDraft => 'مسودة';

  @override
  String get statusPaid => 'مسدَّدة';

  @override
  String get statusOpen => 'مفتوحة';

  @override
  String statusOverdueDays(String days) {
    return 'متأخرة $days يوماً';
  }

  @override
  String get newInvoice => 'فاتورة جديدة';

  @override
  String get myCompany => 'منشأتي';

  @override
  String get homeTab => 'الرئيسية';

  @override
  String get businessLabel => 'أعمال';

  @override
  String get debitLabel => 'مدينة';

  @override
  String get creditLabel => 'دائنة';

  @override
  String get latestInvoices => 'آخر الفواتير';

  @override
  String get noInvoicesHint =>
      'لا توجد فواتير بعد — أنشئ أول فاتورة من الزر أدناه.';

  @override
  String get companyNetPosition => 'صافي مركز المنشأة';

  @override
  String get companyNetHint => 'النقد، زائد ذمم العملاء، ناقص ذمم الموردين.';

  @override
  String overdueInvoicesValue(String count, String amount) {
    return '$count فاتورة متأخرة بقيمة $amount';
  }

  @override
  String get viewReport => 'عرض التقرير';

  @override
  String get showArchivedCategories => 'إظهار التصنيفات المؤرشفة';

  @override
  String get noCategoriesYet => 'لا توجد تصنيفات بعد — أضف أول تصنيف لك.';

  @override
  String get editAction => 'تعديل';

  @override
  String get archiveAction => 'أرشفة';

  @override
  String get unarchiveAction => 'إلغاء الأرشفة';

  @override
  String get addCategory => 'إضافة تصنيف';

  @override
  String get editCategory => 'تعديل التصنيف';

  @override
  String get typeExpense => 'مصروف';

  @override
  String get typeIncome => 'دخل';

  @override
  String get typeBoth => 'كلاهما';

  @override
  String get typeIncomeExpense => 'دخل ومصروف';

  @override
  String get noTemplatesYet =>
      'لا توجد قوالب بعد — أضف قالباً لعملية متكررة لإنشائها بضغطة واحدة.';

  @override
  String get deleteTemplate => 'حذف القالب';

  @override
  String get addTemplate => 'إضافة قالب';

  @override
  String get templateName => 'اسم القالب';

  @override
  String get noteOptional => 'الملاحظة (اختياري)';

  @override
  String get enterAmountAboveZero => 'أدخل مبلغاً أكبر من صفر';

  @override
  String get forecastFailed => 'تعذر بناء التوقّع';

  @override
  String get forecastDisclaimer =>
      'هذا توقّع تقديري فقط، مبني على رصيدك الحالي والتزاماتك المعروفة (فواتير غير مدفوعة، اشتراكات نشطة، عمليات متكررة). لا يشمل أي دخل أو مصروف غير متوقَّع، وليس ضماناً لما سيحصل فعلاً.';

  @override
  String get days30 => '30 يوم';

  @override
  String get days60 => '60 يوم';

  @override
  String get days90 => '90 يوم';

  @override
  String get projectedBalance => 'الرصيد المتوقَّع';

  @override
  String get currentBalance => 'الرصيد الحالي';

  @override
  String projectedAfterDays(String days) {
    return 'الرصيد المتوقَّع بعد $days يوم';
  }

  @override
  String get balanceMayGoNegative => 'الرصيد متوقَّع يصير سالباً';

  @override
  String negativeBalanceHint(String date) {
    return 'بحسب التزاماتك الحالية، الرصيد ممكن ينزل تحت الصفر بتاريخ $date.';
  }

  @override
  String get noCommitmentsInPeriod => 'لا توجد التزامات معروفة ضمن هذه الفترة.';

  @override
  String get expectedCommitments => 'الالتزامات المتوقَّعة';
}
