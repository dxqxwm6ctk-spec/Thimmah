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
  String get profileScreenTitle => 'الملف الشخصي';

  @override
  String get profilePhotoHint => 'اضغط لتغيير الصورة';

  @override
  String get profileNameLabel => 'الاسم';

  @override
  String get profileNameHint => 'اكتب اسمك';

  @override
  String get profilePhoneLabel => 'رقم الهاتف';

  @override
  String get profilePhoneHint => 'مثال: 0790000000';

  @override
  String get profileEmailLabel => 'البريد الإلكتروني';

  @override
  String get profileEmailReadOnlyHint =>
      'مرتبط بحساب الدخول، لا يمكن تغييره هنا';

  @override
  String get profileSaveAction => 'حفظ';

  @override
  String get profileSavedMessage => 'تم حفظ الملف الشخصي';

  @override
  String get profileSaveFailedMessage =>
      'تعذّر حفظ الملف الشخصي، حاول مرة أخرى';

  @override
  String get profilePhotoUploadFailedMessage =>
      'تعذّر رفع الصورة، حاول مرة أخرى';

  @override
  String get profileNameRequiredMessage => 'الاسم مطلوب';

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
  String get savingsCircles => 'الجمعيات';

  @override
  String get savingsCircleLabel => 'جمعية';

  @override
  String get calendarExpenseLabel => 'مصروف';

  @override
  String get calendarIncomeLabel => 'دخل';

  @override
  String get calendarPaidBadge => 'مدفوعة';

  @override
  String get calendarDayEmpty => 'ما في شي بهاليوم';

  @override
  String get calendarMonthSpent => 'صرفت';

  @override
  String get calendarMonthEarned => 'دخل';

  @override
  String get calendarMonthUpcoming => 'مستحقات';

  @override
  String get paymentMessages => 'رسائل الدفع';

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
  String get authTagline => 'ديونك، إيجاراتك، ومساحاتك المشتركة';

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
      'الاشتراكات غير متاحة حالياً. تأكد من الإنترنت وجرّب بعد شوي.';

  @override
  String get subActivated => 'تم تفعيل اشتراكك، شكراً لك';

  @override
  String get purchaseFailed => 'تعذّر إتمام العملية، حاول مرة أخرى';

  @override
  String get subRestored => 'تمت استعادة اشتراكك';

  @override
  String get noPriorSub => 'ما لقينا اشتراكاً سابقاً على هذا الحساب';

  @override
  String get proTagline => 'مصاريفك بتتسجّل لحالها، وتقاريرك وخططك جاهزة';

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
  String get renewsOn => 'نهاية الفترة الحالية';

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

  @override
  String get reconcileBalanceTitle => 'تسوية الرصيد';

  @override
  String get selectAccount => 'اختر الحساب';

  @override
  String get recordedBalanceLabel => 'الرصيد المسجَّل';

  @override
  String get actualBalanceLabel => 'الرصيد الفعلي';

  @override
  String get reconcileIncomeAdjustment => 'تعديل بالزيادة (قيد دخل)';

  @override
  String get reconcileExpenseAdjustment => 'تعديل بالنقص (قيد مصروف)';

  @override
  String reconcileAdjustmentDetails(String amount) {
    return 'سيُنشأ قيد تسوية بقيمة $amount لتسوية الرصيد';
  }

  @override
  String get reconciliationSuccessMessage => 'تمّت تسوية الرصيد بنجاح';

  @override
  String get confirmReconciliationButton => 'تأكيد تسوية الرصيد';

  @override
  String get noAccountsYet => 'لا توجد حسابات مضافة بعد';

  @override
  String get addExpenseSheetTitle => 'مصروف جديد';

  @override
  String get deleteAccountConfirmTitle => 'حذف الحساب نهائياً';

  @override
  String get deleteAccountTypeConfirmHint => 'اكتب «حذف» للتأكيد';

  @override
  String get confirmDeleteForever => 'حذف الحساب بشكل دائم';

  @override
  String rentInDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بعد $count يوم',
      many: 'بعد $count يوماً',
      few: 'بعد $count أيام',
      two: 'بعد يومين',
      one: 'غداً',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String rentDaysLate(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'متأخر $count يوم',
      many: 'متأخر $count يوماً',
      few: 'متأخر $count أيام',
      two: 'متأخر يومين',
      one: 'متأخر يوماً',
    );
    return '$_temp0';
  }

  @override
  String rentMonthsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count شهر',
      many: '$count شهراً',
      few: '$count أشهر',
      two: 'شهران',
      one: 'شهر واحد',
    );
    return '$_temp0';
  }

  @override
  String rentPaymentsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دفعة',
      many: '$count دفعة',
      few: '$count دفعات',
      two: 'دفعتين',
      one: 'دفعة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get rentPropertyApartment => 'شقة';

  @override
  String get rentPropertyHouse => 'منزل';

  @override
  String get rentPropertyOffice => 'مكتب';

  @override
  String get rentPropertyShop => 'محل';

  @override
  String get rentPropertyOther => 'أخرى';

  @override
  String get rentMethodCash => 'نقداً';

  @override
  String get rentMethodBankTransfer => 'تحويل بنكي';

  @override
  String get rentMethodCheque => 'شيك';

  @override
  String get rentStatusPaidShort => 'مدفوع ✓';

  @override
  String get rentStatusAwaiting => 'بانتظار التأكيد';

  @override
  String get rentStatusUpcoming => 'قادم';

  @override
  String rentLinePaid(String date) {
    return 'مدفوع · $date';
  }

  @override
  String rentLineAwaitingLandlord(String date) {
    return 'بانتظار تأكيد المؤجّر · $date';
  }

  @override
  String rentLineDueSoon(String date) {
    return 'مستحق قريباً · $date';
  }

  @override
  String rentLineUpcoming(String date) {
    return 'قادم · $date';
  }

  @override
  String get rentOptional => 'اختياري';

  @override
  String get rentGenericError => 'تعذّر إتمام العملية، حاول مرة أخرى';

  @override
  String get rentTitle => 'الإيجارات';

  @override
  String get rentHaveInviteCode => 'لديّ رمز دعوة';

  @override
  String get rentNew => 'إيجار جديد';

  @override
  String get rentEmptyTitle => 'ابدأ بإضافة أول إيجار لك';

  @override
  String get rentEmptyBody =>
      'نحسب الدفعات الشهرية تلقائياً، ونذكّرك قبل كل موعد.';

  @override
  String get rentAdd => 'إضافة إيجار';

  @override
  String get rentHaveLandlordCode => 'لديك رمز دعوة من المؤجّر؟';

  @override
  String get rentLandlordQuestion => 'مؤجّر؟';

  @override
  String get rentLandlordPitch =>
      'تتبّع عقاراتك ومن دفع ومن تأخّر. الدفعات تدخل «المال» كدخل.';

  @override
  String get rentTenantQuestion => 'مستأجر؟';

  @override
  String get rentTenantPitch =>
      'لا تفوّت موعداً، واحتفظ بإيصال لكل شهر. الدفعات تدخل كمصروف.';

  @override
  String get rentThisMonthLandlord => 'إيجارات هذا الشهر';

  @override
  String get rentThisMonthTenant => 'إيجارك هذا الشهر';

  @override
  String get rentCountProperties => 'عقارات';

  @override
  String get rentCountContracts => 'عقود';

  @override
  String get rentCountTenants => 'مستأجرين';

  @override
  String get rentPaidTile => 'المدفوع';

  @override
  String get rentDueTile => 'المستحق';

  @override
  String get rentLateTile => 'المتأخر';

  @override
  String get rentSearchHint => 'ابحث بالمستأجر أو العقار';

  @override
  String get rentFilterAll => 'الكل';

  @override
  String get rentFilterPaid => 'مدفوع';

  @override
  String get rentFilterDue => 'مستحق';

  @override
  String get rentFilterLate => 'متأخر';

  @override
  String get rentFilterUpcoming => 'قادم';

  @override
  String get rentNoMatches => 'لا توجد عقود مطابقة';

  @override
  String rentDueDayShort(String day) {
    return 'يوم $day';
  }

  @override
  String get rentRoleTenant => 'مستأجر';

  @override
  String get rentEnded => 'منتهٍ';

  @override
  String get rentWhoAreYou => 'من أنت في هذا العقد؟';

  @override
  String get rentIAmLandlord => 'أنا مؤجّر';

  @override
  String get rentIAmLandlordHint => 'أستلم الإيجار — يُسجَّل كدخل';

  @override
  String get rentIAmTenant => 'أنا مستأجر';

  @override
  String get rentIAmTenantHint => 'أدفع الإيجار — يُسجَّل كمصروف';

  @override
  String get rentContinue => 'متابعة';

  @override
  String get rentTheTenant => 'المستأجر';

  @override
  String get rentTheLandlord => 'المؤجّر';

  @override
  String get rentEditContract => 'تعديل العقد';

  @override
  String rentStepOf(String step, String total) {
    return 'الخطوة $step من $total';
  }

  @override
  String get rentNextContractDetails => 'التالي: تفاصيل العقد';

  @override
  String get rentSaveChanges => 'حفظ التعديلات';

  @override
  String get rentSave => 'حفظ الإيجار';

  @override
  String get rentPropertyAndTenant => 'العقار والمستأجر';

  @override
  String get rentPropertyAndLandlord => 'العقار والمؤجّر';

  @override
  String get rentPropertyName => 'اسم العقار';

  @override
  String get rentPropertyNameHint => 'مثال: شقة عبدون';

  @override
  String get rentPropertyType => 'النوع';

  @override
  String get rentAddress => 'العنوان';

  @override
  String get rentAddressHint => 'الحي، الشارع';

  @override
  String get rentUnit => 'الوحدة';

  @override
  String get rentUnitHint => '4ب';

  @override
  String get rentPropertyPhoto => 'صورة العقار';

  @override
  String get rentAdded => 'تمت الإضافة';

  @override
  String get rentFromContacts => 'من جهات الاتصال';

  @override
  String get rentName => 'الاسم';

  @override
  String get rentTenantNameHint => 'اسم المستأجر';

  @override
  String get rentLandlordNameHint => 'اسم المؤجّر';

  @override
  String get rentPhone => 'رقم الهاتف';

  @override
  String get rentContractDetails => 'تفاصيل العقد';

  @override
  String get rentMonthlyExpected => 'الإيجار الشهري المتوقّع';

  @override
  String get rentMonthly => 'الإيجار الشهري';

  @override
  String get rentStartDate => 'بداية العقد';

  @override
  String get rentEndDate => 'نهاية العقد';

  @override
  String get rentDueDate => 'موعد الدفع';

  @override
  String rentDueDayOfMonth(String day) {
    return 'يوم $day من الشهر';
  }

  @override
  String get rentDeposit => 'التأمين';

  @override
  String get rentAmountType => 'قيمة الإيجار';

  @override
  String get rentVariable => 'متغيّرة';

  @override
  String get rentFixed => 'ثابتة';

  @override
  String get rentAttachContract => 'إرفاق العقد';

  @override
  String get rentImageOrPdf => 'صورة أو PDF';

  @override
  String get rentScheduleWillCreate => 'سننشئ ';

  @override
  String get rentScheduleWillBecome => 'سيصبح الجدول ';

  @override
  String rentScheduleAmount(String amount) {
    return ' بقيمة $amount';
  }

  @override
  String rentScheduleRange(String from, String to) {
    return '، من $from حتى $to.';
  }

  @override
  String get rentScheduleVariableHint =>
      ' يمكنك تعديل المبلغ عند تسجيل كل دفعة.';

  @override
  String get rentPhoneContacts => 'جهات اتصال الهاتف';

  @override
  String get rentFromPeople => 'من «الناس» في ذمّة';

  @override
  String get rentContactsFailed => 'تعذّر فتح جهات الاتصال';

  @override
  String get rentNoPeopleYet => 'لا يوجد أشخاص في قائمة «الناس» بعد';

  @override
  String get rentEnterPropertyName => 'اكتب اسم العقار';

  @override
  String get rentEnterMonthly => 'أدخل قيمة الإيجار الشهري';

  @override
  String get rentNotFound => 'العقد غير موجود';

  @override
  String get rentSharing => 'المشاركة';

  @override
  String get rentShareWithTenant => 'مشاركة مع المستأجر';

  @override
  String get rentReminders => 'التذكيرات';

  @override
  String get rentProposeRenewal => 'اقتراح تجديد';

  @override
  String get rentDepositSettlement => 'تسوية التأمين';

  @override
  String get rentEndContract => 'إنهاء العقد';

  @override
  String get rentDeleteContract => 'حذف العقد';

  @override
  String get rentEndedSettled => 'انتهى العقد وتمّت تسوية التأمين.';

  @override
  String get rentEndedNote => 'انتهى هذا العقد.';

  @override
  String get rentRecordPayment => 'تسجيل دفعة';

  @override
  String get rentIPaid => 'دفعت الإيجار';

  @override
  String rentTenantExpenseNote(String category) {
    return 'كل دفعة تُسجَّل كمصروف في فئة «$category».';
  }

  @override
  String get rentPayments => 'الدفعات';

  @override
  String rentPaidOf(String paid, String total) {
    return '$paid من $total مدفوعة';
  }

  @override
  String get rentSharedActivity => 'النشاط المشترك';

  @override
  String get rentVisibleToBoth => 'يراه الطرفان';

  @override
  String rentTenantLabel(String name) {
    return 'المستأجر: $name';
  }

  @override
  String rentUnitLabel(String unit) {
    return 'وحدة $unit';
  }

  @override
  String rentLandlordLabel(String name) {
    return 'المؤجّر: $name';
  }

  @override
  String rentLinkedWith(String name) {
    return 'مرتبط مع $name';
  }

  @override
  String get rentNextPayment => 'الدفعة القادمة';

  @override
  String get rentYourNextRent => 'إيجارك القادم';

  @override
  String get rentDuration => 'المدة';

  @override
  String get rentEnds => 'ينتهي';

  @override
  String rentPaidInYear(String year) {
    return 'دفعت في $year';
  }

  @override
  String get rentContractEnds => 'ينتهي العقد';

  @override
  String get rentShowLess => 'عرض أقل';

  @override
  String get rentShowFullHistory => 'عرض السجل الكامل';

  @override
  String rentFlaggedBy(String name) {
    return 'طلب $name تصحيح المعلومات';
  }

  @override
  String get rentInviteExpired => 'انتهت صلاحية الدعوة';

  @override
  String get rentAwaitingAcceptance => 'بانتظار قبول الدعوة';

  @override
  String get rentSendNewInviteHint => 'أرسل دعوة جديدة ليربط المستأجر العقد.';

  @override
  String rentInviteCodeLabel(String code) {
    return 'رمز الدعوة: $code';
  }

  @override
  String get rentSendNewInvite => 'إرسال دعوة جديدة';

  @override
  String get rentResend => 'إعادة الإرسال';

  @override
  String rentReference(String ref) {
    return 'مرجع $ref';
  }

  @override
  String get rentAwaitingYourConfirmation => 'بانتظار تأكيدك';

  @override
  String get rentProofAttached => 'إثبات التحويل مرفق';

  @override
  String get rentView => 'عرض';

  @override
  String get rentConfirmReceipt => 'تأكيد الاستلام';

  @override
  String get rentNotReceived => 'لم يصلني';

  @override
  String rentRenewalOfferFrom(String name) {
    return 'اقتراح تجديد من $name';
  }

  @override
  String get rentDepositReady => 'تسوية التأمين جاهزة';

  @override
  String rentPerMonth(String amount) {
    return '$amount شهرياً';
  }

  @override
  String get rentReviewDeductions => 'راجع الخصومات ووافق أو اعترض';

  @override
  String get rentYou => 'أنت';

  @override
  String rentActLinked(String name) {
    return '$name قبل الدعوة وربط العقد';
  }

  @override
  String rentActProofSent(String month, String name) {
    return '$name أرسل إثبات دفع $month';
  }

  @override
  String rentActReported(String month, String name) {
    return '$name أبلغ بدفع $month';
  }

  @override
  String rentActReceiptSent(String month) {
    return 'أُرسل إيصال $month تلقائياً';
  }

  @override
  String rentActConfirmed(String month, String name) {
    return '$name أكّد دفعة $month';
  }

  @override
  String rentActRejected(String month, String name) {
    return '$name: لم تصل دفعة $month';
  }

  @override
  String rentActMaintenance(String name) {
    return '$name أرسل طلب صيانة';
  }

  @override
  String rentActPostpone(String month, String name) {
    return '$name طلب تأجيل دفعة $month';
  }

  @override
  String rentActRenewal(String name) {
    return '$name اقترح تجديد العقد';
  }

  @override
  String rentActDeposit(String name) {
    return '$name أرسل تسوية التأمين';
  }

  @override
  String rentActOther(String name) {
    return '$name أرسل طلباً';
  }

  @override
  String get rentOutRenewalAccepted => 'قُبل التجديد';

  @override
  String get rentOutDepositSettled => 'تمّت تسوية التأمين';

  @override
  String get rentOutAccepted => 'قُبل الطلب';

  @override
  String get rentOutRejected => 'رُفض الطلب';

  @override
  String get rentOutDone => 'اكتمل طلب الصيانة';

  @override
  String get rentOutUpdated => 'تحدّث الطلب';

  @override
  String get rentNoActivity => 'لا يوجد نشاط بعد.';

  @override
  String get rentOpenRequests => 'الطلبات المفتوحة';

  @override
  String get rentRequests => 'الطلبات';

  @override
  String get rentContractFile => 'ملف العقد';

  @override
  String rentContractShareText(String property) {
    return 'عقد $property';
  }

  @override
  String get rentOpen => 'فتح';

  @override
  String get rentRevertTitle => 'إلغاء تسجيل الدفعة؟';

  @override
  String rentRevertBody(String month) {
    return 'ستُحذف حركة $month من «المال» أيضاً.';
  }

  @override
  String get rentCancel => 'تراجع';

  @override
  String get rentRevertAction => 'إلغاء التسجيل';

  @override
  String get rentDeleteTitle => 'حذف العقد؟';

  @override
  String get rentDeleteBody =>
      'تبقى الدفعات المسجّلة في «المال» كما هي، ويُحذف العقد وجدوله فقط.';

  @override
  String get rentDelete => 'حذف';

  @override
  String get rentJustNow => 'الآن';

  @override
  String rentMinutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count دقيقة',
      few: 'قبل $count دقائق',
      two: 'قبل دقيقتين',
      one: 'قبل دقيقة',
    );
    return '$_temp0';
  }

  @override
  String rentHoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قبل $count ساعة',
      few: 'قبل $count ساعات',
      two: 'قبل ساعتين',
      one: 'قبل ساعة',
    );
    return '$_temp0';
  }

  @override
  String rentTodayAt(String time) {
    return 'اليوم · $time';
  }

  @override
  String get rentImageLoadFailed => 'تعذّر تحميل الصورة';

  @override
  String rentReportSent(String name) {
    return 'أُرسل الإبلاغ إلى $name';
  }

  @override
  String get rentRecordRentPayment => 'تسجيل دفعة إيجار';

  @override
  String get rentAmountReceived => 'المبلغ المستلم';

  @override
  String get rentAmountPaid => 'المبلغ المدفوع';

  @override
  String get rentPaymentDate => 'تاريخ الدفع';

  @override
  String rentTodayDate(String date) {
    return 'اليوم، $date';
  }

  @override
  String get rentPaymentMethod => 'طريقة الدفع';

  @override
  String get rentReferenceNumber => 'رقم المرجع';

  @override
  String get rentReferenceHint => 'رقم الحوالة أو الشيك';

  @override
  String get rentGoesToIncome => 'تُسجَّل كدخل في «المال»';

  @override
  String get rentGoesToExpense => 'تُسجَّل كمصروف في «المال»';

  @override
  String get rentAddAccountFirst => 'أضف حساباً في «المال» أولاً';

  @override
  String rentAccountCategory(String account, String category) {
    return 'الحساب: $account · الفئة: $category';
  }

  @override
  String get rentConfirmPayment => 'تأكيد الدفع';

  @override
  String get rentEnterValidAmount => 'أدخل مبلغاً صحيحاً';

  @override
  String rentReportTo(String name) {
    return 'إبلاغ $name بالدفع';
  }

  @override
  String get rentPaymentProof => 'إثبات الدفع';

  @override
  String get rentTransferScreenshot => 'لقطة التحويل';

  @override
  String get rentAttachScreenshot => 'أرفق لقطة التحويل';

  @override
  String rentReportNote(String name) {
    return 'يُسجَّل كمصروف عندك الآن، ويُعلَّم «مؤكّد» بعد موافقة $name.';
  }

  @override
  String rentSendTo(String name) {
    return 'إرسال لـ$name';
  }

  @override
  String get rentStepReport => 'تُبلغ';

  @override
  String rentStepConfirms(String name) {
    return 'يؤكّد $name';
  }

  @override
  String get rentStepReceipt => 'يصلك الإيصال';

  @override
  String get rentTakePhoto => 'التقاط صورة';

  @override
  String get rentFromGallery => 'من المعرض';

  @override
  String get rentShareNeedsLogin => 'المشاركة تتطلّب تسجيل الدخول لدى الطرفين';

  @override
  String rentWhatTheyWillSee(String name) {
    return 'ما سيراه $name';
  }

  @override
  String get rentSeeTermsStatus => 'القيمة والمواعيد وحالة الدفعات';

  @override
  String get rentEssential => 'أساسي';

  @override
  String get rentReceipts => 'الإيصالات';

  @override
  String get rentNoFileYet => 'لم يُرفق ملف بعد';

  @override
  String get rentPrivateNotes => 'ملاحظاتك الخاصة';

  @override
  String get rentStaysWithYou => 'تبقى عندك فقط';

  @override
  String get rentSendInviteVia => 'أرسل الدعوة عبر';

  @override
  String get rentWhatsApp => 'واتساب';

  @override
  String get rentMessage => 'رسالة';

  @override
  String get rentQrCode => 'رمز QR';

  @override
  String get rentCodeCreatedOnSend => 'يُنشأ الرمز عند الإرسال';

  @override
  String get rentCopy => 'نسخ';

  @override
  String rentSharePrivacyNote(String name) {
    return 'لن يرى $name حساباتك ولا عقاراتك الأخرى. الرمز صالح 7 أيام، ويحتاج $name تسجيل الدخول في ذمّة.';
  }

  @override
  String get rentSendInvite => 'إرسال الدعوة';

  @override
  String rentInviteMessage(String amount, String code, String property) {
    return 'أدعوك لربط عقد إيجار «$property» ($amount شهرياً) في تطبيق ذمّة.\nافتح ذمّة ← المال ← الإيجارات ← «لديّ رمز دعوة» وأدخل الرمز:\n$code\nالرمز صالح 7 أيام.';
  }

  @override
  String get rentInviteSubject => 'دعوة لربط عقد إيجار';

  @override
  String get rentScanToLink => 'امسح للربط';

  @override
  String rentScanHint(String name) {
    return 'يمسحه $name بكاميرا هاتفه فيفتح ذمّة على الدعوة مباشرة.';
  }

  @override
  String get rentDone => 'تمّ';

  @override
  String get rentCodeCopied => 'نُسخ رمز الدعوة';

  @override
  String get rentReceiptNotFound => 'الإيصال غير موجود';

  @override
  String get rentAwaitingLandlordConfirmation => 'بانتظار تأكيد المؤجّر';

  @override
  String get rentPaidDone => 'تمّ الدفع';

  @override
  String rentReceiptFor(String month) {
    return 'إيصال $month';
  }

  @override
  String rentAddedAsIncome(String category) {
    return 'أُضيف كدخل في «المال» · $category';
  }

  @override
  String rentAddedAsExpense(String category) {
    return 'أُضيف كمصروف في «المال» · $category';
  }

  @override
  String get rentReceiptTitle => 'إيصال استلام إيجار';

  @override
  String get rentBrand => 'ذمّة';

  @override
  String get rentAmountLabel => 'المبلغ';

  @override
  String get rentSavePdf => 'حفظ PDF';

  @override
  String get rentShare => 'مشاركة';

  @override
  String get rentRowProperty => 'العقار';

  @override
  String get rentRowPeriod => 'الفترة';

  @override
  String get rentRowMethod => 'الطريقة';

  @override
  String get rentRowReference => 'المرجع';

  @override
  String get rentBeforeDue => 'قبل موعد الإيجار';

  @override
  String get rentRemindMeBefore => 'ذكّرني قبل';

  @override
  String get rentBefore => 'قبل';

  @override
  String rentDaysBeforeWord(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'يوماً',
      few: 'أيام',
      two: 'يومين',
      one: 'يوم',
    );
    return '$_temp0';
  }

  @override
  String get rentOnDueDay => 'يوم الاستحقاق';

  @override
  String get rentWhenLate => 'عند التأخّر';

  @override
  String get rentLateSchedule =>
      'بعد يوم من الموعد، ثم كل 3 أيام حتى يُسجَّل الدفع.';

  @override
  String get rentBeforeExpiry => 'قبل انتهاء العقد';

  @override
  String get rentPreview => 'معاينة';

  @override
  String get rentBrandInitial => 'ذ';

  @override
  String rentReminderPreview(String amount, String property, String when) {
    return 'إيجار $property ($amount) يستحق $when.';
  }

  @override
  String get rentStatsTitle => 'إحصائيات الإيجار';

  @override
  String get rentIncomeThisYear => 'دخل الإيجارات هذه السنة';

  @override
  String get rentCollected => 'محصّل';

  @override
  String get rentMonthlyAverage => 'متوسط شهري';

  @override
  String get rentCollectionRate => 'نسبة التحصيل';

  @override
  String get rentSummary => 'الملخّص';

  @override
  String get rentIncomeAsLandlord => 'دخل الإيجارات (كمؤجّر)';

  @override
  String get rentExpenseAsTenant => 'مصاريف الإيجار (كمستأجر)';

  @override
  String get rentCurrentlyLate => 'متأخر حالياً';

  @override
  String get rentNet => 'صافي الإيجارات';

  @override
  String get rentInviteNeedsLogin =>
      'سجّل الدخول وفعّل المزامنة السحابية لقبول دعوة إيجار.';

  @override
  String get rentEnterInviteCode => 'أدخل رمز الدعوة';

  @override
  String get rentInviteCodeHint =>
      'الرمز يصلك من المؤجّر عبر رسالة أو واتساب — 6 أحرف وأرقام.';

  @override
  String get rentViewInvite => 'عرض الدعوة';

  @override
  String get rentInvitesYou => 'يدعوك لربط عقد إيجار';

  @override
  String rentPerMonthSuffix(String currency) {
    return '$currency / شهرياً';
  }

  @override
  String get rentContractTerm => 'مدة العقد';

  @override
  String get rentOnAccept => 'عند القبول';

  @override
  String rentPromiseExpense(String category) {
    return 'تظهر الدفعات عندك كمصروف في فئة «$category».';
  }

  @override
  String rentPromiseReminders(String name) {
    return 'تذكير قبل كل موعد، وإيصال بعد كل دفعة يؤكّدها $name.';
  }

  @override
  String rentPromisePrivacy(String name) {
    return 'لا يرى $name أي شيء من حساباتك أو مصاريفك.';
  }

  @override
  String rentSentOn(String date) {
    return 'أُرسلت $date';
  }

  @override
  String rentExpires(String when) {
    return 'تنتهي $when';
  }

  @override
  String get rentAcceptAndLink => 'قبول وربط العقد';

  @override
  String get rentInfoWrong => 'المعلومات غير صحيحة';

  @override
  String get rentEnterFullCode => 'أدخل رمز الدعوة كاملاً';

  @override
  String get rentInvalidCode => 'الرمز غير صحيح أو انتهت صلاحيته';

  @override
  String get rentWhatToCorrect => 'ما الذي يحتاج تصحيحاً؟';

  @override
  String get rentCorrectionHint => 'مثال: الإيجار 240 وليس 250';

  @override
  String get rentSendToLandlord => 'إرسال للمؤجّر';

  @override
  String get rentReturnedForCorrection => 'أُعيدت الدعوة للمؤجّر ليصحّحها';

  @override
  String rentTag(String month) {
    return 'إيجار · $month';
  }

  @override
  String get rentNotLinked => 'العقد غير مرتبط';

  @override
  String rentWithName(String name, String property) {
    return '$property · مع $name';
  }

  @override
  String get rentNewRequest => 'طلب جديد';

  @override
  String rentOpenCount(String n) {
    return 'مفتوحة · $n';
  }

  @override
  String get rentClosed => 'مغلقة';

  @override
  String get rentNoOpenRequests => 'لا توجد طلبات مفتوحة';

  @override
  String get rentNoClosedRequests => 'لا توجد طلبات مغلقة';

  @override
  String get rentFromYou => 'منك';

  @override
  String rentFromName(String name) {
    return 'من $name';
  }

  @override
  String rentPostponeTitle(String month) {
    return 'تأجيل دفعة $month';
  }

  @override
  String rentPlusDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count يوماً',
      few: '+$count أيام',
      two: '+يومين',
      one: '+يوم',
    );
    return '$_temp0';
  }

  @override
  String get rentAccept => 'قبول';

  @override
  String get rentDecline => 'رفض';

  @override
  String get rentPostponeAcceptNote =>
      'عند القبول يتغيّر موعد الاستحقاق والتذكيرات تلقائياً.';

  @override
  String rentRenewalLine(String amount) {
    return 'تجديد العقد · $amount';
  }

  @override
  String rentDepositLine(String amount) {
    return 'تسوية التأمين · خصومات $amount';
  }

  @override
  String get rentMaintenanceRequest => 'طلب صيانة';

  @override
  String get rentRequest => 'طلب';

  @override
  String get rentKindMaintenance => 'صيانة';

  @override
  String get rentKindRenewalWish => 'طلب تجديد';

  @override
  String get rentKindOther => 'أخرى';

  @override
  String get rentKindPostpone => 'تأجيل دفعة';

  @override
  String get rentKindRenewal => 'تجديد العقد';

  @override
  String get rentStepSent => 'أُرسل';

  @override
  String get rentStepInProgress => 'قيد المتابعة';

  @override
  String get rentSendRenewalOffer => 'إرسال اقتراح تجديد';

  @override
  String get rentAwaitingYourReply => 'بانتظار ردّك';

  @override
  String get rentAwaitingReply => 'بانتظار الرد';

  @override
  String get rentCounterOffer => 'عرض مضاد';

  @override
  String get rentObjection => 'اعتراض';

  @override
  String get rentAccepted => 'مقبول';

  @override
  String get rentDeclined => 'مرفوض';

  @override
  String get rentShortReplyOptional => 'ردّ قصير (اختياري)';

  @override
  String get rentDeclineReason => 'سبب الرفض';

  @override
  String get rentReplyHint => 'مثال: الفنّي قادم يوم السبت الساعة 10';

  @override
  String get rentSend => 'إرسال';

  @override
  String rentToName(String name, String property) {
    return 'إلى $name · $property';
  }

  @override
  String get rentNothingToPostpone => 'لا توجد دفعات غير مسجّلة لتأجيلها.';

  @override
  String get rentPaymentField => 'الدفعة';

  @override
  String get rentNewDate => 'الموعد الجديد';

  @override
  String get rentPickDate => 'اختر التاريخ';

  @override
  String get rentReason => 'السبب';

  @override
  String get rentDescription => 'الوصف';

  @override
  String get rentHintMaintenance =>
      'مثال: تسريب ماء تحت مغسلة المطبخ منذ يومين.';

  @override
  String get rentHintPostpone => 'مثال: الراتب يتأخّر هذا الشهر.';

  @override
  String get rentHintRenewal => 'مثال: أرغب بتجديد العقد لسنة أخرى.';

  @override
  String get rentHintOther => 'اكتب طلبك';

  @override
  String get rentPhotos => 'صور';

  @override
  String get rentPriority => 'الأولوية';

  @override
  String get rentUrgent => 'عاجل';

  @override
  String get rentNormal => 'عادي';

  @override
  String get rentSendRequest => 'إرسال الطلب';

  @override
  String get rentDescribeRequest => 'اكتب وصفاً للطلب';

  @override
  String get rentPickPaymentAndDate => 'اختر الدفعة والموعد الجديد';

  @override
  String get rentToday => 'اليوم';

  @override
  String get rentYesterday => 'أمس';

  @override
  String get rentOfferNotFound => 'الاقتراح غير موجود';

  @override
  String get rentYourRenewalOffer => 'اقتراحك للتجديد';

  @override
  String rentRenewTitle(String property) {
    return 'تجديد عقد $property';
  }

  @override
  String get rentCurrent => 'الحالي';

  @override
  String get rentProposed => 'المقترح';

  @override
  String get rentRentRow => 'الإيجار';

  @override
  String get rentStarts => 'يبدأ';

  @override
  String get rentYearlyDifference => 'الفرق على السنة';

  @override
  String rentYouProposedCounter(String amount, String name) {
    return 'اقترحت $amount — بانتظار ردّ $name';
  }

  @override
  String rentTenantProposes(String amount) {
    return 'المستأجر يقترح $amount';
  }

  @override
  String rentReplyBy(String date) {
    return 'يرجى الرد قبل $date';
  }

  @override
  String get rentRenewalAcceptedNote =>
      'قُبل التجديد وأُنشئت الدفعات الجديدة للطرفين.';

  @override
  String get rentOfferClosed => 'أُغلق هذا الاقتراح.';

  @override
  String get rentAcceptRenewal => 'قبول التجديد';

  @override
  String get rentProposeOtherAmount => 'اقتراح مبلغ آخر';

  @override
  String rentAcceptCreatesPayments(String payments) {
    return 'عند القبول ننشئ $payments جديدة تلقائياً للطرفين.';
  }

  @override
  String rentAdoptAndResend(String amount) {
    return 'اعتماد $amount وإعادة الإرسال';
  }

  @override
  String get rentWithdrawOffer => 'سحب الاقتراح';

  @override
  String get rentWithdrawnReply => 'سحب المؤجّر الاقتراح';

  @override
  String rentRenewalIntro(String end, String start) {
    return 'العقد الحالي ينتهي $end. التجديد يبدأ $start.';
  }

  @override
  String get rentProposedMonthly => 'الإيجار الشهري المقترح';

  @override
  String get rentReplyDeadline => 'آخر موعد للرد';

  @override
  String get rentMessageToTenant => 'رسالة للمستأجر';

  @override
  String get rentRenewalNoteHint =>
      'مثال: زيادة بسيطة بسبب ارتفاع رسوم الخدمات.';

  @override
  String get rentSendOffer => 'إرسال الاقتراح';

  @override
  String get rentEnterProposedRent => 'أدخل قيمة الإيجار المقترحة';

  @override
  String rentOfferSentReply(String amount) {
    return 'أُرسل اقتراح تجديد بقيمة $amount';
  }

  @override
  String get rentReplacedReply => 'استُبدل باقتراح معدّل';

  @override
  String get rentShortMessageOptional => 'رسالة قصيرة (اختياري)';

  @override
  String get rentContractEnded => 'انتهى العقد';

  @override
  String get rentRefundToYou => 'المُعاد لك';

  @override
  String get rentRefundToTenant => 'المُعاد للمستأجر';

  @override
  String rentOutOfDeposit(String amount) {
    return 'من أصل تأمين $amount';
  }

  @override
  String get rentDeductions => 'الخصومات';

  @override
  String get rentNoDeductions => 'لا خصومات — يُعاد التأمين كاملاً.';

  @override
  String get rentDeductionsTotal => 'مجموع الخصومات';

  @override
  String get rentAddDeduction => 'إضافة خصم';

  @override
  String rentDeductionsAddedBy(String date, String name) {
    return 'أضاف $name الخصومات · $date';
  }

  @override
  String rentObjectionTo(String item) {
    return 'اعتراض على «$item»';
  }

  @override
  String get rentSettlementDone => 'تمّت التسوية وأُغلق العقد عند الطرفين.';

  @override
  String get rentSettlementTenantNote =>
      'بعد الموافقة يُسجَّل المبلغ كدخل عندك، ويُغلق العقد عند الطرفين.';

  @override
  String get rentSettlementLandlordNote =>
      'كل خصم يحتاج دليلاً أو بنداً في العقد. بعد موافقة المستأجر يُغلق العقد عند الطرفين.';

  @override
  String get rentSendSettlement => 'إرسال التسوية للمستأجر';

  @override
  String rentApproveAndReceive(String amount) {
    return 'موافقة واستلام $amount';
  }

  @override
  String get rentObjectToItem => 'اعتراض على بند';

  @override
  String get rentDropAndResend => 'حذف البند وإعادة الإرسال';

  @override
  String get rentDepositDeduction => 'خصم من التأمين';

  @override
  String get rentItem => 'البند';

  @override
  String get rentItemHint => 'مثال: إصلاح مقبض الباب';

  @override
  String get rentEvidence => 'الدليل';

  @override
  String get rentEvidenceHint => 'فاتورة الفنّي / حسب البند 7 في العقد';

  @override
  String get rentAddAction => 'إضافة';

  @override
  String get rentEnterItemAndAmount => 'اكتب البند والمبلغ';

  @override
  String get rentDeductionNeedsEvidence =>
      'كل خصم يحتاج دليلاً أو بنداً في العقد';

  @override
  String get rentSendObjection => 'إرسال الاعتراض';

  @override
  String get rentReplacedSettlementReply => 'استُبدلت بتسوية معدّلة';

  @override
  String get rentRoleLandlord => 'مؤجّر';

  @override
  String rentLinkedSince(String date) {
    return 'مرتبط منذ $date';
  }

  @override
  String get rentActive => 'نشط';

  @override
  String get rentStopped => 'متوقف';

  @override
  String rentTheySee(String name) {
    return 'يراه $name';
  }

  @override
  String get rentTheyDontSee => 'لا يراه';

  @override
  String get rentSeesPayments => 'الدفعات وحالاتها';

  @override
  String get rentSeesReceiptsFile => 'الإيصالات وملف العقد';

  @override
  String get rentSeesRequestsActivity => 'الطلبات والنشاط';

  @override
  String get rentSeesReports => 'بلاغات الدفع والإثباتات';

  @override
  String get rentSeesYourRequests => 'طلباتك';

  @override
  String get rentSeesYourResponses => 'قبولك أو اعتراضك';

  @override
  String get rentHiddenAccounts => 'حساباتك ورصيدك';

  @override
  String get rentHiddenProperties => 'عقاراتك الأخرى';

  @override
  String get rentHiddenExpenses => 'مصاريفك الأخرى';

  @override
  String get rentHiddenContracts => 'عقودك الأخرى';

  @override
  String get rentPermissions => 'الصلاحيات';

  @override
  String get rentCanReportPayments => 'يمكنه الإبلاغ عن دفعة';

  @override
  String get rentCanSendRequests => 'يمكنه إرسال طلبات';

  @override
  String get rentAutoSendReceipt => 'إرسال الإيصال تلقائياً بعد التأكيد';

  @override
  String get rentStopSharing => 'إيقاف المشاركة';

  @override
  String get rentUnlink => 'فك الربط';

  @override
  String rentStopSharingNote(String name) {
    return 'يبقى العقد عندك كما هو، ويحتفظ $name بإيصالاته.';
  }

  @override
  String get rentUnlinkNote => 'تبقى نسختك من العقد والإيصالات عندك.';

  @override
  String get rentStopSharingTitle => 'إيقاف المشاركة؟';

  @override
  String rentStopSharingBody(String name) {
    return 'لن يرى $name أي تحديث جديد على هذا العقد. لا يُحذف أي سجل سابق.';
  }

  @override
  String get rentStop => 'إيقاف';

  @override
  String get spaceKindTrip => 'رحلة';

  @override
  String get spaceKindFlat => 'سكن مشترك';

  @override
  String get spaceKindFamily => 'عائلة';

  @override
  String get spaceKindFriends => 'أصدقاء';

  @override
  String get spaceKindProject => 'مشروع';

  @override
  String get spaceKindOther => 'أخرى';

  @override
  String get spaceCategoryFood => 'مطاعم';

  @override
  String get spaceCategoryStay => 'سكن';

  @override
  String get spaceCategoryTransport => 'مواصلات';

  @override
  String get spaceCategoryActivities => 'أنشطة';

  @override
  String get spaceCategoryGroceries => 'بقالة';

  @override
  String get spaceCategoryUtilities => 'فواتير';

  @override
  String get spaceCategoryOther => 'أخرى';

  @override
  String get spaceNotFound => 'المساحة غير موجودة';

  @override
  String get spaceExpenseNotFound => 'المصروف غير موجود';

  @override
  String get spaceArchivedTitle => 'مساحات مؤرشفة';

  @override
  String get spaceNoArchived => 'لا مساحات مؤرشفة';

  @override
  String spaceMembersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أعضاء',
      many: '$count عضواً',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return '$_temp0';
  }

  @override
  String get spaceWhoPaid => 'من دفع';

  @override
  String get spaceShares => 'الحصص';

  @override
  String get spaceGiftNoDebtNote => 'دفعة هدية — بلا ذمّة على أحد.';

  @override
  String get spaceDeleteExpenseTitle => 'حذف المصروف؟';

  @override
  String get spaceDeleteExpenseBody =>
      'تُحذف حركته من «المال» أيضاً لو كانت مسجَّلة.';

  @override
  String get spaceEditTitle => 'تعديل المساحة';

  @override
  String get spaceName => 'الاسم';

  @override
  String get spaceDate => 'التاريخ';

  @override
  String get spaceBudget => 'الميزانية';

  @override
  String get spaceSaveShort => 'حفظ';

  @override
  String get spaceFromReceipt => 'من إيصال';

  @override
  String get spaceExpenseName => 'اسم المصروف';

  @override
  String get spacePaid => 'دفع';

  @override
  String spacePeopleCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أشخاص',
      many: '$count شخصاً',
      few: '$count أشخاص',
      two: 'شخصان',
      one: 'شخص واحد',
    );
    return '$_temp0';
  }

  @override
  String get spaceMoreThanOnePerson => 'أكثر من شخص';

  @override
  String get spaceGiftPaymentNoDebt => 'دفعة هدية — بلا ذمّة';

  @override
  String get spaceSplitMethod => 'طريقة التقسيم';

  @override
  String get spaceSplitEqual => 'بالتساوي';

  @override
  String get spaceSplitExact => 'مبالغ';

  @override
  String get spaceSplitShares => 'حصص';

  @override
  String get spaceSplitForEveryone => 'عن الكل';

  @override
  String spaceSharesExceedTotal(String amount) {
    return 'الحصص أكبر من المبلغ بـ$amount';
  }

  @override
  String spaceRemainingUnassigned(String amount) {
    return 'باقي $amount لم توزَّع';
  }

  @override
  String get spaceGuestSuffix => 'ضيف';

  @override
  String get spaceEnterAmountHint =>
      'أدخل المبلغ لمعرفة الأثر على «المال» والذمم.';

  @override
  String spaceWillRecordGift(String amount) {
    return 'يُسجَّل $amount مصروفاً هدية بلا ذمّة على أحد.';
  }

  @override
  String spaceWillRecordDebtOnly(String amount) {
    return 'يُسجَّل $amount ذمّة عليك بالمساحة، بلا حركة بحسابك.';
  }

  @override
  String spaceWillRecordExpenseAndCredit(
    String paid,
    String credit,
    num count,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'أشخاص',
      one: 'شخص',
    );
    return 'يُسجَّل $paid مصروفاً في حسابك، و$credit ذمّة لك على $count $_temp0.';
  }

  @override
  String get spaceExpenses => 'المصاريف';

  @override
  String get spaceExpenseSingular => 'مصروف';

  @override
  String get spaceYourTurnTitle => 'دورك في مشتريات البيت';

  @override
  String get spaceRecurringBills => 'فواتير متكرّرة';

  @override
  String get spaceAdd => 'إضافة';

  @override
  String get spaceNoRecurringBillsYet =>
      'لا فواتير متكرّرة بعد — إنترنت، كهرباء، إيجار...';

  @override
  String get spaceThisMonth => 'هذا الشهر';

  @override
  String get spaceWhoPaidWhatNote => 'ما دفعه كل شخص من المصاريف المشتركة';

  @override
  String spaceFairnessTurnNote(String most, String least) {
    return '$most دفع آخر مرّتين · $least الأقل مساهمة';
  }

  @override
  String spacePayerSuffix(String name) {
    return 'يدفع $name';
  }

  @override
  String get spaceLinkedToRentContract => 'مرتبط بعقد الإيجارات';

  @override
  String get spaceVariableAmount => 'مبلغ متغيّر';

  @override
  String spaceFixedMonthlyAmount(String amount, String payer) {
    return '$amount · شهرياً$payer';
  }

  @override
  String spaceDueDayOfMonth(String day) {
    return 'يوم $day من الشهر';
  }

  @override
  String get spaceDeleteRecurringBillTitle => 'حذف الفاتورة المتكرّرة؟';

  @override
  String get spaceRecurringBillTitle => 'فاتورة متكرّرة';

  @override
  String get spaceBillNameHint => 'إنترنت، كهرباء، إيجار...';

  @override
  String get spaceAmount => 'المبلغ';

  @override
  String get spaceFixed => 'ثابت';

  @override
  String get spaceVariable => 'متغيّر';

  @override
  String get spaceDueDate => 'يوم الاستحقاق';

  @override
  String get spaceWhoPays => 'من يدفع';

  @override
  String get spaceLinkToRentContract => 'ربط بعقد إيجار';

  @override
  String get spaceNoLink => 'بلا ربط';

  @override
  String get spaceNextInviteMembers => 'التالي: دعوة الأعضاء';

  @override
  String spaceCreateWithMembersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أعضاء',
      many: '$count عضواً',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return 'إنشاء المساحة · $_temp0';
  }

  @override
  String get spaceNewSpace => 'مساحة جديدة';

  @override
  String get spaceNameHintTrip => 'مثال: رحلة العقبة';

  @override
  String get spaceNameHintFlat => 'مثال: شقة الجبيهة';

  @override
  String get spaceNameHintFamily => 'مثال: مصروف البيت';

  @override
  String get spaceNameHintGeneric => 'اسم المساحة';

  @override
  String get spaceWorkMethod => 'طريقة العمل';

  @override
  String get spaceModeSplitTitle => 'كلٌّ يدفع ونتحاسب';

  @override
  String get spaceModeSplitBody => 'من يدفع يُسجّل، وذمّة تحسب من له ومن عليه.';

  @override
  String get spaceModePotTitle => 'صندوق مشترك';

  @override
  String get spaceModePotBody =>
      'الكل يساهم في رصيد واحد، والمصاريف تُسحب منه.';

  @override
  String get spaceWhoIsWithYou => 'مَن معك؟';

  @override
  String get spaceAdminTag => 'مشرف';

  @override
  String get spaceGuest => 'ضيف';

  @override
  String get spaceFromYourContacts => 'من ذممك';

  @override
  String get spaceNoPeopleYet => 'لا يوجد أشخاص بقائمة «الناس» بعد';

  @override
  String get spaceGuestInfoNote =>
      'الضيف يُحسب في التقسيم من الآن. يصله رابط، وعندما يسجّل تنتقل حصّته إلى حسابه.';

  @override
  String get spaceGuestNameTitle => 'اسم الضيف';

  @override
  String get spaceGuestNameHint => 'مثال: دانة';

  @override
  String get spaceEnterName => 'اكتب اسم المساحة';

  @override
  String get spaceYourBalanceInSpace => 'رصيدك في المساحة';

  @override
  String get spaceOwedToYouShort => 'لك';

  @override
  String get spaceOwedByYouShort => 'عليك';

  @override
  String spaceYouPaidAmount(String amount) {
    return 'دفعت $amount';
  }

  @override
  String spaceYourShareAmount(String amount) {
    return 'حصّتك $amount';
  }

  @override
  String get spaceSettleUp => 'تسوية';

  @override
  String get spaceRemindEveryone => 'تذكير الكل';

  @override
  String get spaceBalances => 'الأرصدة';

  @override
  String get spaceActivity => 'النشاط';

  @override
  String spaceDayNumber(num day) {
    return 'اليوم $day';
  }

  @override
  String get spaceNoExpensesYet => 'لا مصاريف بعد';

  @override
  String spaceGiftPayerLine(String name) {
    return '$name دفع عن الجميع · هديّة';
  }

  @override
  String get spaceYouPaidVerb => 'دفعتَ';

  @override
  String spacePersonPaidVerb(String name) {
    return 'دفع $name';
  }

  @override
  String spacePayersCountLine(num count, String amount) {
    return '$count دافعين · $amount';
  }

  @override
  String get spaceNothing => 'لا شيء';

  @override
  String get spaceEven => 'متعادل';

  @override
  String spaceActivityAdded(String actor, String title) {
    return '$actor أضاف «$title»';
  }

  @override
  String spaceActivityConfirmedReceipt(String to, String from) {
    return '$to أكّد استلام من $from';
  }

  @override
  String get spaceNoActivityYet => 'لا يوجد نشاط بعد.';

  @override
  String get spaceReminderSentToAll => 'أُرسل تذكير لكل من عليه ذمّة';

  @override
  String get spaceSignInToAcceptInvite =>
      'سجّل الدخول وفعّل المزامنة السحابية لقبول دعوة مساحة.';

  @override
  String get spaceInviteCodeHint =>
      'الرمز يصلك من أحد الأعضاء — 6 أحرف وأرقام.';

  @override
  String get spacePreviewInvite => 'عرض الدعوة';

  @override
  String get spaceOneOfTheMembers => 'أحد الأعضاء';

  @override
  String get spaceInvitesYou => 'يدعوك';

  @override
  String get spaceInvitePrivacyNote =>
      'مصاريفك بهالمساحة تدخل حساباتك عندك. لا يرى أحد حساباتك ولا مساحاتك الأخرى.';

  @override
  String get spaceAcceptAndJoin => 'قبول والانضمام';

  @override
  String spaceWhoPaidTitle(String amount, String currency) {
    return 'من دفع؟ · $amount $currency';
  }

  @override
  String spaceSumOfTotal(String sum, String total) {
    return '$sum من $total';
  }

  @override
  String spaceRemainingAmount(String amount) {
    return 'باقٍ $amount';
  }

  @override
  String spaceExcessAmount(String amount) {
    return 'زيادة $amount';
  }

  @override
  String spaceDistributeRemainingFirst(String amount) {
    return 'وزّع $amount المتبقية أولاً';
  }

  @override
  String get spaceDone => 'تم';

  @override
  String spacePotSubtitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أعضاء',
      many: '$count عضواً',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return 'صندوق مشترك · $_temp0';
  }

  @override
  String get spaceSettings => 'الإعدادات';

  @override
  String get spaceInThePot => 'في الصندوق';

  @override
  String spaceSpentOfBudgetThisMonth(String spent, String budget) {
    return 'صُرف $spent من $budget هذا الشهر';
  }

  @override
  String spaceRunwayDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'يكفي نحو $days يوم',
      many: 'يكفي نحو $days يوماً',
      few: 'يكفي نحو $days أيام',
      two: 'يكفي نحو يومين',
      one: 'يكفي نحو يوم',
    );
    return '$_temp0';
  }

  @override
  String get spaceDeposit => 'إيداع';

  @override
  String get spaceWithdrawal => 'صرف';

  @override
  String get spaceMonthContributions => 'مساهمات الشهر';

  @override
  String get spaceLastSpent => 'آخر ما صُرف';

  @override
  String get spaceNoPotSpendingYet => 'لا مصاريف من الصندوق بعد.';

  @override
  String get spacePersonalExpenseSuffix => 'مصروف شخصي';

  @override
  String spaceReminderSentTo(String name) {
    return 'أُرسل تذكير لـ$name';
  }

  @override
  String get spaceRemindShort => 'ذكّر';

  @override
  String get spaceDepositToPot => 'إيداع بالصندوق';

  @override
  String get spaceWithdrawalFromPot => 'صرف من الصندوق';

  @override
  String get spaceWhoContributed => 'مين ساهم';

  @override
  String get spaceNote => 'ملاحظة';

  @override
  String get spaceMonthContributionHint => 'مساهمة الشهر';

  @override
  String get spacePotSpendingHint => 'كارفور، فاتورة مياه...';

  @override
  String get spaceSplitByReceipt => 'تقسيم حسب الفاتورة';

  @override
  String get spaceTapNamesUnderItem => 'اضغط على الأسماء تحت كل بند';

  @override
  String get spaceAddItem => 'إضافة بند';

  @override
  String get spaceTaxAndServicePrefix => '+ ضريبة وخدمة';

  @override
  String get spaceConfirmSplit => 'تأكيد التقسيم';

  @override
  String get spacePhotographReceiptHint => 'صوّر الفاتورة أو اخترها من المعرض';

  @override
  String get spaceOnDeviceOcrNote =>
      'نقرأ البنود تلقائياً على جهازك — الصورة ما تغادره.';

  @override
  String get spaceCamera => 'كاميرا';

  @override
  String get spaceGallery => 'المعرض';

  @override
  String get spaceEnterItemsManually => 'إدخال البنود يدوياً';

  @override
  String get spaceNoItemsRead => 'لم تُقرأ بنود';

  @override
  String spaceItemsReadAutomatically(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'قُرئت $count بنود تلقائياً',
      many: 'قُرئ $count بنداً تلقائياً',
      few: 'قُرئت $count بنود تلقائياً',
      two: 'قُرئ بندان تلقائياً',
      one: 'قُرئ بند واحد تلقائياً',
    );
    return '$_temp0';
  }

  @override
  String get spaceEveryoneTag => 'الكل';

  @override
  String get spaceReceiptReadFailed =>
      'تعذّرت قراءة الفاتورة — أدخل البنود يدوياً';

  @override
  String get spaceNewItem => 'بند جديد';

  @override
  String get spaceReceiptDefaultTitle => 'فاتورة';

  @override
  String get spaceSettingsTitle => 'إعدادات المساحة';

  @override
  String spaceMembersCountHeading(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أعضاء',
      many: '$count عضواً',
      few: '$count أعضاء',
      two: 'عضوان',
      one: 'عضو واحد',
    );
    return 'الأعضاء · $_temp0';
  }

  @override
  String get spaceAddMember => 'إضافة عضو';

  @override
  String get spaceSharingAndInvite => 'المشاركة والدعوة';

  @override
  String get spaceShareWithOthers => 'مشاركة مع الآخرين';

  @override
  String get spaceLeaveSpace => 'مغادرة المساحة';

  @override
  String get spaceDeleteSpace => 'حذف المساحة';

  @override
  String get spaceGuestNoAccount => 'ضيف بلا حساب';

  @override
  String spaceRemoveMemberTitle(String name) {
    return 'إزالة $name؟';
  }

  @override
  String get spaceRemove => 'إزالة';

  @override
  String spaceInviteShareMessage(String name, String code) {
    return 'أدعوك لمساحة «$name» في ذمّة. افتح ذمّة ← المال ← المساحات ← «لديّ رمز دعوة» وأدخل:\n$code';
  }

  @override
  String get spaceLeaveSpaceQuestion => 'مغادرة المساحة؟';

  @override
  String get spaceDeleteSpaceQuestion => 'حذف المساحة؟';

  @override
  String get spaceLeaveSpaceNote =>
      'يبقى سجلّك بها كما هو، ويحتفظ الباقون بنسختهم.';

  @override
  String get spaceDeleteSpaceNote =>
      'تبقى المصاريف المسجَّلة في «المال» كما هي.';

  @override
  String get spaceLeaveShort => 'مغادرة';

  @override
  String spaceSettleTitle(String name) {
    return 'تسوية $name';
  }

  @override
  String spaceExpensesCountSubtitle(String name, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصروفاً',
      many: '$count مصروفاً',
      few: '$count مصاريف',
      two: 'مصروفان',
      one: 'مصروف واحد',
    );
    return '$name · $_temp0';
  }

  @override
  String get spaceAllSettledNote => 'كل الأرصدة متعادلة — لا تحويلات مطلوبة.';

  @override
  String spaceTransfersInsteadOf(num count, num theoretical) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count تحويلات فقط',
      two: 'تحويلان فقط',
      one: 'تحويل واحد فقط',
    );
    return '$_temp0 بدل $theoretical';
  }

  @override
  String get spaceSimplifiedDebtsNote => 'بسّطنا الذمم بين الأعضاء';

  @override
  String spaceRecordReceivedFrom(String name) {
    return 'تسجيل ما وصلك من $name';
  }

  @override
  String get spaceSettlementRecordsIncomeNote =>
      'التسوية تُسجَّل دخلاً في حسابك وتُغلق الذمّة عند الطرفين.';

  @override
  String get spaceMethodTransfer => 'تحويل';

  @override
  String get spaceMethodPartial => 'جزئي';

  @override
  String get spaceFullAmount => 'كامل المبلغ';

  @override
  String get spaceReceivedConfirm => 'تم الاستلام';

  @override
  String get spaceEnterValidAmount => 'أدخل مبلغاً صحيحاً';

  @override
  String get spaceSharingRequiresSignIn => 'المشاركة تتطلّب تسجيل الدخول';

  @override
  String spaceShareSpaceTitle(String name) {
    return 'مشاركة «$name»';
  }

  @override
  String spaceLocalMembersWillMove(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count أعضاء محليون سينتقلون',
      two: 'عضوان محليان سينتقلان',
      one: 'عضو محلي واحد سينتقل',
    );
    return '$_temp0 للمساحة المشتركة';
  }

  @override
  String get spaceLocalMembersGuestNote =>
      'الأعضاء المحليون (بدون حساب فعلي) يبقون كضيوف — يدعوهم الأعضاء الحقيقيون لاحقاً بنفس رمز المساحة.';

  @override
  String get spaceCodeCreatedOnSend => 'يُنشأ الرمز عند الإرسال';

  @override
  String get spaceCopy => 'نسخ';

  @override
  String get spaceSendInvite => 'إرسال الدعوة';

  @override
  String get spaceInviteCodeCopied => 'نُسخ رمز الدعوة';

  @override
  String spaceStatisticsTitle(String name) {
    return 'إحصائيات $name';
  }

  @override
  String get spaceTotalExpenses => 'إجمالي المصاريف';

  @override
  String spacePerPersonAmount(String amount) {
    return 'نحو $amount للشخص';
  }

  @override
  String spaceExpensesCountShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count مصروفاً',
      many: '$count مصروفاً',
      few: '$count مصاريف',
      two: 'مصروفان',
      one: 'مصروف واحد',
    );
    return '$_temp0';
  }

  @override
  String get spaceByCategory => 'حسب الفئة';

  @override
  String get spaceByMember => 'حسب العضو';

  @override
  String get spaceShare => 'مشاركة';

  @override
  String get spaceTripEnded => 'انتهت الرحلة';

  @override
  String spaceDaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count يوم',
      many: '$count يوماً',
      few: '$count أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get spaceSummaryTitle => 'ملخّص المساحة';

  @override
  String spaceCostTotal(String name, String amount, String currency) {
    return '$name كلّفت $amount $currency';
  }

  @override
  String spaceUnderBudgetBy(String amount) {
    return 'أقل من الميزانية بـ$amount';
  }

  @override
  String spaceOverBudgetBy(String amount) {
    return 'أكثر من الميزانية بـ$amount';
  }

  @override
  String get spaceTopPayer => 'الأكثر دفعاً';

  @override
  String get spaceMostExpensiveDay => 'أغلى يوم';

  @override
  String get spaceAllSettledAmongEveryone => 'تمّت التسوية بين الجميع';

  @override
  String get spaceStillUnsettled => 'لسا في ذمم غير مسوّاة';

  @override
  String get spaceUnarchive => 'إلغاء الأرشفة';

  @override
  String get spaceArchiveSpace => 'أرشفة المساحة';

  @override
  String get spaceShareSummaryAsPdf => 'مشاركة الملخّص كـ PDF';

  @override
  String get spaceStatistics => 'الإحصائيات';

  @override
  String get spacesTitle => 'المساحات';

  @override
  String get spaceHaveInviteCode => 'لديّ رمز دعوة';

  @override
  String get spaceStartFirstSpace => 'ابدأ أول مساحة مشتركة';

  @override
  String get spaceEmptyStateBody =>
      'رحلة، سكن مشترك، أو عائلة — كل مصروف يُقسَّم لحظة إضافته، والتسوية تصير بأقل عدد تحويلات.';

  @override
  String get spaceHaveInviteCodeQuestion => 'لديك رمز دعوة؟';

  @override
  String get spaceOwedToYouAcrossSpaces => 'لك في كل المساحات';

  @override
  String spaceArchivedCount(num count) {
    return 'مساحات مؤرشفة · $count';
  }

  @override
  String get spaceNoActivityShort => 'لا نشاط بعد';

  @override
  String spaceLastActivity(String date) {
    return 'آخر نشاط $date';
  }

  @override
  String spaceSpentOfBudget(String spent, String budget, String currency) {
    return '$spent من ميزانية $budget $currency';
  }

  @override
  String get spaceEndsToday => 'ينتهي اليوم';

  @override
  String spaceDaysLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'باقي $count يوم',
      many: 'باقي $count يوماً',
      few: 'باقي $count أيام',
      two: 'باقي يومان',
      one: 'باقي يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get debtsAndPeopleShortcut => 'الديون والأشخاص';

  @override
  String get sharedSpacesShortcut => 'المساحات';

  @override
  String get searchByNoteOrPerson => 'ابحث بالملاحظة أو الشخص';

  @override
  String get personShort => 'شخص';

  @override
  String get needsFollowUp => 'بحاجة لمتابعة';

  @override
  String get theRest => 'الباقي';

  @override
  String get owedToMeTotal => 'لك عند الناس';

  @override
  String get owedByMeTotal => 'عليك للناس';

  @override
  String netInYourFavor(String amount) {
    return 'الصافي $amount لصالحك';
  }

  @override
  String netAgainstYou(String amount) {
    return 'الصافي $amount عليك';
  }

  @override
  String get recordFirstDebt => 'سجّل أول ذمّة';

  @override
  String get recordFirstDebtHint =>
      'أضف شخص أعطيته أو أخذت منه مصاري، وذمّة بتحفظ الحساب وبتذكّر الطرفين.';

  @override
  String get addPersonAction => 'إضافة شخص';

  @override
  String get chooseFromContacts => 'اختيار من جهات الاتصال';

  @override
  String get orStartWith => 'أو ابدأ بـ';

  @override
  String get iGaveSomeoneMoney => 'أعطيت حدا مصاري';

  @override
  String get iTookMoneyFromSomeone => 'أخذت من حدا مصاري';

  @override
  String get sharedExpenseWithGroup => 'مصروف مشترك مع مجموعة';

  @override
  String get contactPickFailed => 'تعذّر اختيار جهة الاتصال';

  @override
  String get owedToMeShort => 'لك';

  @override
  String get owedByMeShort => 'عليك';

  @override
  String overdueByDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'متأخر $days يوم',
      many: 'متأخر $days يوماً',
      few: 'متأخر $days أيام',
      two: 'متأخر يومين',
      one: 'متأخر يوماً',
    );
    return '$_temp0';
  }

  @override
  String get dueTodayLabel => 'مستحق اليوم';

  @override
  String dueInDaysLabel(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'مستحق بعد $days يوم',
      many: 'مستحق بعد $days يوماً',
      few: 'مستحق بعد $days أيام',
      two: 'مستحق بعد يومين',
      one: 'مستحق بعد يوم',
    );
    return '$_temp0';
  }

  @override
  String get billShort => 'فاتورة';

  @override
  String get overdueSection => 'متأخرة';

  @override
  String get thisWeekSection => 'هذا الأسبوع';

  @override
  String get laterSection => 'لاحقاً';

  @override
  String get dueWithin7Days => 'مستحق خلال 7 أيام';

  @override
  String billsCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count فواتير',
      many: '$count فاتورة',
      few: '$count فواتير',
      two: 'فاتورتان',
      one: 'فاتورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String overdueCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count متأخرة',
      many: '$count متأخرة',
      few: '$count متأخرة',
      two: 'متأخرتان',
      one: 'متأخرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String wasDueOn(String date) {
    return 'كان مستحق $date';
  }

  @override
  String get electricityBill => 'كهرباء';

  @override
  String get waterBill => 'مياه';

  @override
  String get internetBill => 'إنترنت';

  @override
  String get mobileBill => 'موبايل';

  @override
  String get gasBill => 'غاز';

  @override
  String get schoolInstallmentBill => 'قسط مدرسة';

  @override
  String get noBillsYet => 'ما في فواتير لسا';

  @override
  String get noBillsYetHint =>
      'أضف فواتيرك الشهرية، وذمّة بتذكّرك قبل موعدها وبتسجّلها بمصاريفك لما تدفعها.';

  @override
  String get startWithOneOfThese => 'ابدأ بواحدة من هدول';

  @override
  String get scanBill => 'تصوير فاتورة';

  @override
  String get createAccountAction => 'إنشاء حساب';

  @override
  String get accountTypeSetting => 'نوع الحساب';

  @override
  String get accountTypeBusinessHint => 'التبديل لا يحذف أي بيانات';

  @override
  String get accountTypePersonalHint => 'التبديل لا يحذف أي بيانات';

  @override
  String get accountTypeBusiness => 'أعمال';

  @override
  String get accountTypePersonal => 'شخصي';

  @override
  String get privateModeSetting => 'الوضع الخاص';

  @override
  String get privateModeHint => 'إخفاء المبالغ في كل الشاشات';

  @override
  String get appLockSetting => 'قفل التطبيق';

  @override
  String get appLockOnHint => 'Face ID أو بصمة الإصبع';

  @override
  String get autoLockSetting => 'القفل التلقائي';

  @override
  String get autoLockAfterMinute => 'بعد دقيقة';

  @override
  String get sectionNotifications => 'الإشعارات';

  @override
  String get remindersSetting => 'التذكيرات';

  @override
  String get enabledLabel => 'مفعّلة';

  @override
  String get sectionPreferences => 'التفضيلات';

  @override
  String get defaultCurrencySetting => 'العملة الافتراضية';

  @override
  String get defaultCurrencyHint => 'العملة المستعملة بكل الشاشات';

  @override
  String get backupAndRestoreSetting => 'النسخ الاحتياطي والاستعادة';

  @override
  String get editHistorySetting => 'سجلّ التعديلات';

  @override
  String get sectionSupport => 'الدعم';

  @override
  String get helpAndSupportSetting => 'المساعدة والدعم';

  @override
  String get privacyAndTermsSetting => 'الخصوصية والشروط';

  @override
  String aboutVersionLine(String version) {
    return 'ذمّة · الإصدار $version';
  }

  @override
  String get couldNotOpenLink => 'تعذّر فتح الرابط';

  @override
  String get letsStart => 'لنبدأ';

  @override
  String get welcomeToApp => 'أهلاً بك في ذمّة';

  @override
  String get needsYourAttention => 'يحتاج انتباهك';

  @override
  String allCountLabel(num count) {
    return 'الكل · $count';
  }

  @override
  String get viewAllAction => 'عرض الكل';

  @override
  String get remindAction => 'ذكّره';

  @override
  String get viewAction => 'عرض';

  @override
  String get expenseAction => 'مصروف';

  @override
  String get incomeAction => 'دخل';

  @override
  String get newDebtAction => 'ذمّة جديدة';

  @override
  String get scanAction => 'تصوير';

  @override
  String get setUpYourThimmah => 'جهّز ذمّتك';

  @override
  String stepOfThree(num step) {
    return '$step من 3';
  }

  @override
  String get addCurrentBalance => 'أضف رصيدك الحالي';

  @override
  String get addCurrentBalanceHint => 'نقد أو حساب بنكي';

  @override
  String get recordFirstDebtStep => 'سجّل أول ذمّة';

  @override
  String get recordFirstDebtStepHint => 'مين إلك عنده أو مين إله عندك';

  @override
  String get addBillOrRentStep => 'أضف فاتورة أو إيجار';

  @override
  String get addBillOrRentStepHint => 'وذمّة بتذكّرك قبل الموعد';

  @override
  String get startAction => 'ابدأ';

  @override
  String get autoLockImmediate => 'فوراً';

  @override
  String get autoLockOneMinute => 'بعد دقيقة';

  @override
  String get autoLockFiveMinutes => 'بعد 5 دقائق';

  @override
  String get autoLockFifteenMinutes => 'بعد 15 دقيقة';

  @override
  String get orSeparator => 'أو';

  @override
  String get pcPasteTooltip => 'لصق رسالة';

  @override
  String get pcEmptyTitle => 'ما في عمليات جديدة';

  @override
  String get pcEmptyBody =>
      'لما توصلك رسالة دفع من البنك رح تظهر هون لتأكّدها.';

  @override
  String pcPendingCount(Object count) {
    return 'بانتظار التأكيد ($count)';
  }

  @override
  String get pcPasteTitle => 'لصق رسالة من البنك';

  @override
  String get pcPasteHint => 'تم خصم 25.500 د.أ من بطاقتك لدى …';

  @override
  String get commonCancel => 'إلغاء';

  @override
  String get pcAnalyze => 'تحليل';

  @override
  String get pcNoPaymentFound => 'ما قدرنا نلاقي عملية دفع واضحة بهالرسالة';

  @override
  String get pcAlreadyAdded => 'هالرسالة انضافت قبل هيك';

  @override
  String get pcAddAccountFirst => 'أضف حساباً أولاً من شاشة المال';

  @override
  String get pcStatusGranted => 'الالتقاط التلقائي مفعّل';

  @override
  String get pcStatusNotGranted => 'الالتقاط التلقائي غير مفعّل';

  @override
  String get pcStatusShortcuts => 'الالتقاط عبر الاختصارات';

  @override
  String get pcStatusUnsupported => 'الالتقاط التلقائي غير متاح هنا';

  @override
  String get pcPrivacy => 'الرسائل تُقرأ على جهازك فقط ولا تُرفع لأي خادم.';

  @override
  String get pcGrantedBody =>
      'أي رسالة دفع من البنك بتوصل لهاتفك رح تظهر هون، ومعها إشعار لتأكيدها.';

  @override
  String get pcNotGrantedBody =>
      'اسمح لذمّتي بقراءة إشعارات تطبيق الرسائل حتى نلتقط رسائل البنك أول ما توصل. منقرأ بس الرسائل اللي فيها مبلغ وكلمات دفع، والباقي ما بينحفظ.';

  @override
  String get pcEnableInSettings => 'فعّل من الإعدادات';

  @override
  String get pcShortcutsCollapsed =>
      'أتمتة الاختصارات بتبعتلنا رسائل البنك تلقائياً.';

  @override
  String get pcShortcutsIntro =>
      'iPhone ما بيسمح للتطبيقات تقرأ الرسائل، بس فيك تخلّي تطبيق «الاختصارات» يبعتها لذمّتي تلقائياً (مرة وحدة بس):';

  @override
  String get pcShortcutsStep1 =>
      'افتح تطبيق «الاختصارات» ← «الأتمتة» ← «أتمتة جديدة».';

  @override
  String get pcShortcutsStep2 =>
      'اختر «رسالة»، وبخانة «تحتوي على» اكتب كلمة بتتكرر برسائل البنك (مثلاً: خصم أو شراء)، أو اختر المرسل.';

  @override
  String get pcShortcutsStep3 => 'اختر «تشغيل فوراً».';

  @override
  String get pcShortcutsStep4 =>
      'أضف إجراء «سجّل رسالة دفع» من ذمّتي، وخلّي «الرسالة» = «مدخل الاختصار».';

  @override
  String get pcShortcutsFooter =>
      'كرّر الأتمتة لكل كلمة أو بنك بدك ياه. يحتاج iOS 17 أو أحدث للتشغيل بلا تأكيد.';

  @override
  String get pcUnsupportedBody =>
      'الالتقاط التلقائي متاح على Android وiPhone (iOS 16+). فيك تلصق نص رسالة البنك يدوياً من الزر فوق.';

  @override
  String pcMatchesBill(Object name) {
    return 'تطابق فاتورة: $name';
  }

  @override
  String get pcDismiss => 'تجاهل';

  @override
  String get pcRecord => 'سجّل';

  @override
  String get pcConfirmTitle => 'تأكيد العملية';

  @override
  String get pcAmount => 'المبلغ';

  @override
  String get pcDescription => 'الوصف';

  @override
  String get commonAccount => 'الحساب';

  @override
  String get commonCategory => 'التصنيف';

  @override
  String get pcPayBillOptional => 'تسديد فاتورة (اختياري)';

  @override
  String get pcNoBill => 'بدون فاتورة';

  @override
  String get pcBillWillBePaid => 'رح تتعلّم الفاتورة مدفوعة.';

  @override
  String get pcRecordInMoney => 'سجّل بالمال';

  @override
  String get pcInvalidAmount => 'أدخل مبلغاً صحيحاً أكبر من صفر';

  @override
  String get pcRecordedBillPaid => 'تم التسجيل وتعليم الفاتورة مدفوعة';

  @override
  String get pcRecorded => 'تم تسجيل العملية';

  @override
  String pcBillNote(Object name) {
    return 'فاتورة: $name';
  }

  @override
  String get scJoinByCode => 'انضم برمز';

  @override
  String get scNewCircle => 'جمعية جديدة';

  @override
  String get scFinishedCircles => 'جمعيات منتهية';

  @override
  String get scEmptyTitle => 'نظّم جمعيتك';

  @override
  String get scEmptyBody =>
      'سجّل الأعضاء وترتيب القبض، وتابع مين دفع بكل دور. منذكّرك بموعد دفعتك ويوم قبضك، وبتظهر كلها بالتقويم.';

  @override
  String get scCreateCircle => 'أنشئ جمعية';

  @override
  String scCardSubtitle(Object count, Object amount, Object frequency) {
    return '$count أعضاء · $amount $frequency';
  }

  @override
  String get scPerRound => 'لكل دور';

  @override
  String scFinished(Object rounds) {
    return 'خلصت الجمعية ✔ — $rounds أدوار';
  }

  @override
  String scCurrentRound(Object round, Object rounds, Object name, Object date) {
    return 'الدور $round من $rounds: $name · $date';
  }

  @override
  String get scYourTurnNow => 'دورك الآن';

  @override
  String scYourTurnOn(Object date) {
    return 'دورك $date';
  }

  @override
  String get scWeekly => 'أسبوعياً';

  @override
  String get scBiweekly => 'كل أسبوعين';

  @override
  String get scMonthly => 'شهرياً';

  @override
  String get scInvalidCode => 'الرمز غير صحيح أو انتهت صلاحيته';

  @override
  String get scJoinTitle => 'انضم لجمعية';

  @override
  String get scJoinNeedsLogin =>
      'الجمعية المشتركة مربوطة بحسابك: بعد الدخول بتختار اسمك من الأعضاء وبتشوف دورك ودفعاتك على جهازك.';

  @override
  String get scSignIn => 'تسجيل الدخول';

  @override
  String get scJoinPrompt => 'اكتب رمز الدعوة اللي بعتلك ياه منظّم الجمعية.';

  @override
  String scOrganizerSuffix(Object name) {
    return ' · المنظّم $name';
  }

  @override
  String get scWhoAreYou => 'إنت مين بالجمعية؟';

  @override
  String get scAlreadyJoined => 'انضم مسبقاً';

  @override
  String scRoundN(Object round) {
    return 'الدور $round';
  }

  @override
  String get scJoinAction => 'انضم للجمعية';

  @override
  String get scMe => 'أنا';

  @override
  String get scContactsFailed => 'ما قدرنا نفتح جهات الاتصال';

  @override
  String get scNoMorePeople => 'ما في أشخاص إضافيين بقائمة «الناس»';

  @override
  String get scAdd => 'إضافة';

  @override
  String get scShuffled => 'تمت القرعة — رتّبنا الأدوار عشوائياً';

  @override
  String get scMemberName => 'اسم العضو';

  @override
  String get scSave => 'حفظ';

  @override
  String get scEditCircle => 'تعديل الجمعية';

  @override
  String get scCircleName => 'اسم الجمعية';

  @override
  String get scCircleNameHint => 'مثلاً: جمعية الشغل';

  @override
  String get scContribution => 'دفعة كل عضو';

  @override
  String get scFirstRoundDate => 'تاريخ أول دور';

  @override
  String scFormSummary(Object rounds, Object pot, Object date) {
    return '$rounds أدوار · كل دور بيقبض $pot · آخر دور $date';
  }

  @override
  String scMembersInOrder(Object count) {
    return 'الأعضاء بترتيب القبض ($count)';
  }

  @override
  String get scDraw => 'قرعة';

  @override
  String get scReorderHint =>
      'اسحب ⠿ لتغيير الترتيب · اضغط على العضو لتعديل اسمه';

  @override
  String get scReorderWarning =>
      'تنبيه: تغيير الترتيب بعد تسجيل دفعات بيغيّر مين صاحب كل دور.';

  @override
  String get scThisIsMe => 'هذا أنا';

  @override
  String get scRemove => 'حذف';

  @override
  String get scNewMemberHint => 'اسم عضو جديد';

  @override
  String get scFromContacts => 'من جهات الاتصال';

  @override
  String get scFromPeople => 'من «الناس»';

  @override
  String get scRemindMe => 'ذكّرني بمواعيد الدفع والقبض';

  @override
  String get scNotesOptional => 'ملاحظات (اختياري)';

  @override
  String get scCreateAction => 'إنشاء الجمعية';

  @override
  String get scSaveChanges => 'حفظ التعديلات';

  @override
  String get scNotFound => 'الجمعية غير موجودة';

  @override
  String get scInviteMembers => 'دعوة الأعضاء';

  @override
  String get scShareSummary => 'مشاركة ملخّص';

  @override
  String get scEdit => 'تعديل';

  @override
  String get scLeaveCircle => 'مغادرة الجمعية';

  @override
  String get scDeleteCircle => 'حذف الجمعية';

  @override
  String get scRounds => 'الأدوار';

  @override
  String get scLeaveConfirmTitle => 'مغادرة الجمعية؟';

  @override
  String get scDeleteConfirmTitle => 'حذف الجمعية؟';

  @override
  String scLeaveConfirmBody(Object name) {
    return 'رح تختفي «$name» من جهازك. الجمعية بتضل عند المنظّم وباقي الأعضاء.';
  }

  @override
  String scDeleteSharedBody(Object name) {
    return 'رح تنحذف «$name» عند كل الأعضاء مع سجل دفعاتها. العمليات اللي سجّلتها بالمال ما بتنحذف.';
  }

  @override
  String scDeleteBody(Object name) {
    return 'رح تنحذف «$name» وكل سجل دفعاتها. العمليات اللي سجّلتها بالمال ما بتنحذف.';
  }

  @override
  String get scLeave => 'مغادرة';

  @override
  String get scDelete => 'حذف';

  @override
  String get scSharedOrganizer =>
      'جمعية مشتركة — إنت المنظّم. الأعضاء بيشوفوا التحديثات على أجهزتهم.';

  @override
  String get scSharedRemoved =>
      'جمعية مشتركة — خانتك انشالت من الجمعية، فيك تغادرها.';

  @override
  String get scSharedMember =>
      'جمعية مشتركة — بتقدر تعلّم دفعتك إنت، والباقي عند المنظّم.';

  @override
  String get scShareTitle => 'شارك الجمعية مع الأعضاء';

  @override
  String get scShareNeedsLogin =>
      'حتى يشوف كل عضو الجمعية ودفعاته على جهازه، لازم تسجّل دخولك أول. لحد هداك فيك تشارك ملخّصاً نصّياً.';

  @override
  String get scLater => 'لاحقاً';

  @override
  String get scInviteHowTo =>
      'كل عضو بيفتح ذمّتي ← الجمعيات ← «انضم برمز»، وبيختار اسمه من القائمة.';

  @override
  String get scRetry => 'إعادة المحاولة';

  @override
  String get scValid7Days => 'صالح لمدة 7 أيام';

  @override
  String get scSendInvite => 'أرسل الدعوة';

  @override
  String scInviteMessage(Object name, Object code) {
    return 'انضم لجمعية «$name» على ذمّتي.\nرمز الدعوة: $code\nأو افتح الرابط: thimmah://app/circles/join?code=$code';
  }

  @override
  String get scNewCode => 'رمز جديد';

  @override
  String get scPotPerRound => 'المبلغ لكل دور';

  @override
  String get scStatContribution => 'الدفعة';

  @override
  String get scStatProgress => 'التقدّم';

  @override
  String get scStatMyTurn => 'دوري';

  @override
  String get scYourPayout => 'دورك تقبض 🎉';

  @override
  String scRecipient(Object name) {
    return 'يقبض: $name';
  }

  @override
  String scPaidCount(Object paid, Object total) {
    return 'دفع $paid من $total';
  }

  @override
  String get scUnmarkAll => 'إلغاء تعليم الكل';

  @override
  String get scMarkAllPaid => 'علّم الكل دافع';

  @override
  String get scRoundPaidOut => 'انسلّم مبلغ هالدور';

  @override
  String get scOrganizerConfirmsPayout => 'المنظّم بيأكّد تسليم المبلغ';

  @override
  String get scPaidOutToYouUndo => 'انسلّم المبلغ لك (تراجع)';

  @override
  String scPaidOutToUndo(Object name) {
    return 'انسلّم المبلغ لـ $name (تراجع)';
  }

  @override
  String get scIReceivedPayout => 'استلمت مبلغ الجمعية';

  @override
  String scHandedOver(Object amount, Object name) {
    return 'تم تسليم $amount لـ$name';
  }

  @override
  String scNameIsMe(Object name) {
    return '$name (أنا)';
  }

  @override
  String get scPaid => 'دفع';

  @override
  String get scNotPaidYet => 'لسا ما دفع';

  @override
  String get scRemindToPay => 'تذكير بالدفع';

  @override
  String scReminderMessage(
    Object name,
    Object circle,
    Object round,
    Object amount,
  ) {
    return 'مرحبا $name، تذكير بدفعة جمعية «$circle» (الدور $round): $amount';
  }

  @override
  String get scRecordPayoutTitle => 'تسجيل القبض بالمال؟';

  @override
  String get scRecordPaymentTitle => 'تسجيل دفعتك بالمال؟';

  @override
  String scRecordIncomeBody(Object amount, Object category) {
    return 'دخل بقيمة $amount تحت تصنيف «$category».';
  }

  @override
  String scRecordExpenseBody(Object amount, Object category) {
    return 'مصروف بقيمة $amount تحت تصنيف «$category».';
  }

  @override
  String get scNo => 'لا';

  @override
  String get scRecordedInMoney => 'انسجّلت بالمال';

  @override
  String scEventMyPayment(Object round) {
    return 'دفعتك · الدور $round';
  }

  @override
  String get scEventMyPayout => 'دورك تقبض';

  @override
  String scNotePayout(Object name) {
    return 'قبض جمعية: $name';
  }

  @override
  String scNotePayment(Object name, Object round) {
    return 'دفعة جمعية: $name (الدور $round)';
  }

  @override
  String scReminderPayTitle(Object name) {
    return 'دفعة جمعية «$name»';
  }

  @override
  String scReminderPayBody(Object round) {
    return 'اليوم موعد دفعتك (الدور $round)';
  }

  @override
  String scReminderPayoutTitle(Object name) {
    return 'جمعية «$name»';
  }

  @override
  String get scReminderMyPayoutBody => 'اليوم دورك تقبض الجمعية 🎉';

  @override
  String scReminderPayoutBody(Object name) {
    return 'اليوم دور $name يقبض';
  }

  @override
  String get subsTitle => 'الاشتراكات';

  @override
  String get subsPerMonth => 'بالشهر';

  @override
  String get subsPerYear => 'بالسنة';

  @override
  String subsActiveCount(Object count) {
    return '$count فعّالة';
  }

  @override
  String subsActiveWithWeek(Object count, Object amount) {
    return '$count فعّالة · $amount هالأسبوع';
  }

  @override
  String get subsYours => 'اشتراكاتك';

  @override
  String get subsPaused => 'موقوفة';

  @override
  String get subsPause => 'إيقاف مؤقت';

  @override
  String get subsResume => 'استئناف';

  @override
  String get subsPausedLabel => 'موقوف';

  @override
  String get subsDueToday => 'اليوم';

  @override
  String subsDueInDays(Object days) {
    return 'خلال $days يوم';
  }

  @override
  String get subsEmptyTitle => 'ما في اشتراكات';

  @override
  String get subsEmptyBody =>
      'أضف نتفلكس، سبوتيفاي، النادي… ومنذكّرك قبل كل تجديد.';

  @override
  String get subsNameHint => 'مثلاً: Netflix';

  @override
  String get subsNextRenewal => 'التجديد الجاي';

  @override
  String get recurrenceDailyShort => 'يومي';

  @override
  String get recurrenceWeeklyShort => 'أسبوعي';

  @override
  String get recurrenceMonthlyShort => 'شهري';

  @override
  String get recurrenceYearlyShort => 'سنوي';

  @override
  String get instTitle => 'الأقساط';

  @override
  String get instLabel => 'قسط';

  @override
  String get instAdd => 'إضافة قسط';

  @override
  String get instEdit => 'تعديل القسط';

  @override
  String get instMonthlyTotal => 'الأقساط الشهرية';

  @override
  String instDropsTo(Object amount, Object months) {
    return 'رح تنزل لـ $amount خلال $months شهر';
  }

  @override
  String get instRemaining => 'المتبقّي';

  @override
  String get instActive => 'نشط';

  @override
  String get instComingUp => 'قادم قريباً';

  @override
  String get instYours => 'أقساطك';

  @override
  String get instFinishedSection => 'أقساط مكتملة';

  @override
  String get instFinished => 'اكتمل';

  @override
  String instOverdueDays(Object days) {
    return 'متأخر $days يوم';
  }

  @override
  String instPaidOf(Object paid, Object total) {
    return '$paid من $total دفعة';
  }

  @override
  String instPaymentOf(Object index, Object total) {
    return 'دفعة $index من $total';
  }

  @override
  String get instEmptyTitle => 'كل أقساطك بمكان واحد';

  @override
  String get instEmptyBody =>
      'جهاز بالتقسيط، تابي، تمارا، قرض… سجّلهم ومنذكّرك قبل كل دفعة ومنحسبلك قديش باقي.';

  @override
  String get instNotFound => 'القسط غير موجود';

  @override
  String instPaidVia(Object provider) {
    return 'بتدفع لـ $provider';
  }

  @override
  String get instAllPaid => 'انسدّ بالكامل 🎉';

  @override
  String instNextDue(Object when) {
    return 'الدفعة الجاية: $when';
  }

  @override
  String get instTotalCost => 'الإجمالي';

  @override
  String get instRemainingPayments => 'دفعات باقية';

  @override
  String instExpectedEnd(Object date) {
    return 'الانتهاء المتوقّع: $date';
  }

  @override
  String get instFirstPayment => 'أول دفعة';

  @override
  String get instLastPayment => 'آخر دفعة';

  @override
  String instMarkPaid(Object number) {
    return 'سدّدت الدفعة $number';
  }

  @override
  String get instUndoLast => 'تراجع عن آخر دفعة';

  @override
  String instRecordExpense(Object amount) {
    return 'سجّل $amount كمصروف بالمال';
  }

  @override
  String get instDeleteTitle => 'حذف القسط؟';

  @override
  String instDeleteBody(Object name) {
    return 'رح ينحذف «$name». العمليات اللي سجّلتها بالمال ما بتنحذف.';
  }

  @override
  String get instWhatFor => 'شو القسط؟';

  @override
  String get instWhatForHint => 'مثلاً: iPhone 17 Pro';

  @override
  String get instProvider => 'الجهة (اختياري)';

  @override
  String get instProviderHint => 'Tabby، البنك، المعرض…';

  @override
  String get instMonthlyAmount => 'القسط الشهري';

  @override
  String get instTotalPayments => 'عدد الدفعات';

  @override
  String get instAlreadyPaid => 'دفعات مسدّدة';

  @override
  String instFormSummary(Object total, Object remaining, Object date) {
    return 'الإجمالي $total · باقي $remaining · آخر دفعة $date';
  }

  @override
  String get instPaysFrom => 'بتندفع من حساب';

  @override
  String get instNoAccount => 'بدون حساب محدد';

  @override
  String get instRemindMe => 'ذكّرني بموعد كل دفعة';

  @override
  String instTransactionNote(Object name, Object number, Object total) {
    return 'قسط: $name ($number/$total)';
  }

  @override
  String instReminderTitle(Object name) {
    return 'قسط «$name»';
  }

  @override
  String instReminderBody(Object number, Object total, Object amount) {
    return 'اليوم موعد الدفعة $number من $total ($amount)';
  }

  @override
  String get goalNotFound => 'الهدف غير موجود';

  @override
  String goalOfWithDays(Object target, Object days) {
    return 'من $target · باقي $days يوم';
  }

  @override
  String goalOfDeadlinePassed(Object target) {
    return 'من $target · فات الموعد';
  }

  @override
  String get goalAddMoney => 'أضف فلوس';

  @override
  String get goalWithdraw => 'اسحب';

  @override
  String goalNeedMonthly(Object amount) {
    return 'محتاج $amount شهرياً عشان تلحق';
  }

  @override
  String get goalReached => 'وصلت لهدفك 🎉';

  @override
  String get goalReachedShort => 'تحقّق';

  @override
  String get goalBalanceOverTime => 'اللي أضفته';

  @override
  String get goalContributions => 'المساهمات';

  @override
  String get goalNoContributions => 'أول ما تضيف فلوس للهدف رح تظهر هون.';

  @override
  String goalAddTitle(Object name) {
    return 'أضف لـ «$name»';
  }

  @override
  String goalWithdrawTitle(Object name) {
    return 'اسحب من «$name»';
  }

  @override
  String goalMonthlyChip(Object amount) {
    return 'المطلوب $amount';
  }

  @override
  String get goalEditTitle => 'تعديل الهدف';

  @override
  String get goalDeadline => 'الموعد';

  @override
  String goalDeleteBody(Object name) {
    return 'رح ينحذف «$name» مع سجل مساهماته.';
  }

  @override
  String get goalsTotalSaved => 'الإجمالي اللي ادّخرته';

  @override
  String goalsPercentOf(Object percent, Object target) {
    return '$percent% من $target';
  }

  @override
  String get goalsYours => 'أهدافك';

  @override
  String get goalsEmptyTitle => 'ابدأ بهدف';

  @override
  String get goalsEmptyBody =>
      'سيارة، سفر، صندوق طوارئ… حدّد المبلغ والموعد ومنقلّك قديش لازم تحط كل شهر.';

  @override
  String goalsRowProgress(Object saved, Object target) {
    return '$saved من $target';
  }

  @override
  String goalDaysLeft(Object days) {
    return 'باقي $days يوم';
  }

  @override
  String get goalOverdue => 'فات الموعد';

  @override
  String get pcHeroEyebrow => 'تتبّع تلقائي';

  @override
  String get pcHeroLine1 => 'كل عملية.';

  @override
  String get pcHeroLine2 => 'تتسجّل تلقائياً.';

  @override
  String get pcHeroBody =>
      'رسالة من البنك أو دفعة بالموبايل؟ بتوصلك هون جاهزة، وإنت بس بتأكّد.';

  @override
  String get pcSourceSms => 'رسائل البنك';

  @override
  String get pcSourceBankApps => 'تطبيقات البنوك والمحافظ';

  @override
  String get pcSourceApplePay => 'Apple Pay';

  @override
  String get pcSourcePaste => 'لصق يدوي';

  @override
  String get pcBankAppsToggle => 'إشعارات تطبيقات البنوك والمحافظ';

  @override
  String get pcBankAppsHint =>
      'كمان التقط إشعارات تطبيق البنك أو المحفظة (مش بس الرسائل). منحفظ بس الإشعارات اللي فيها مبلغ وكلمات دفع.';

  @override
  String get pcApplePayTitle => 'عمليات Apple Pay تلقائياً';

  @override
  String get pcApplePaySteps =>
      'بالاختصارات ← أتمتة جديدة ← «المعاملة» (iOS 17+)، اختر بطاقاتك ← «تشغيل فوراً»، وأضف إجراء «سجّل عملية Apple Pay» وخلّي المبلغ = «المبلغ» والتاجر = «التاجر».';

  @override
  String spentToday(Object amount) {
    return 'اليوم $amount';
  }

  @override
  String get scJoinSignedOutTitle => 'سجّل دخولك أول';

  @override
  String get scCloudOffTitle => 'المشاركة متوقفة حالياً';

  @override
  String get scCloudOffBody =>
      'الجمعيات المشتركة بتحتاج المزامنة السحابية، وهي متوقفة بهالنسخة. فيك تنظّم جمعيتك على جهازك وتشارك ملخّصها بالرسائل.';

  @override
  String get scOk => 'تمام';

  @override
  String get pcGuideTitle => 'إعداد الالتقاط على iPhone';

  @override
  String get pcGuideOpenShortcuts => 'افتح «الاختصارات»';

  @override
  String get pcGuideOpenFailed =>
      'ما قدرنا نفتح «الاختصارات». افتحه من الشاشة الرئيسية.';

  @override
  String get pcGuideFlowMessages => 'رسائل البنك';

  @override
  String get pcGuideFlowApplePay => 'Apple Pay';

  @override
  String pcGuideStepOf(Object current, Object total) {
    return 'الخطوة $current من $total';
  }

  @override
  String get pcGuideBack => 'السابق';

  @override
  String get pcGuideNext => 'التالي';

  @override
  String get pcGuideDone => 'تمام، خلصت';

  @override
  String get pcGuideCta => 'الدليل خطوة بخطوة';

  @override
  String get pcGuideApplePayCta => 'دليل Apple Pay';

  @override
  String get pcGuideApplePayShort =>
      'أي دفعة بـApple Pay بتنضاف لحالها، بالمبلغ واسم التاجر (iOS 17+).';

  @override
  String get pcGuideOpenTitle => 'افتح تطبيق «الاختصارات»';

  @override
  String get pcGuideOpenBody =>
      'تطبيق Apple الموجود أصلاً على جهازك. من تحت اختر تبويب «الأتمتة» (Automation). إذا مش لاقيه، نزّله مجاناً من App Store.';

  @override
  String get pcGuideNewTitle => 'اعمل أتمتة جديدة';

  @override
  String get pcGuideNewBody =>
      'اضغط «+» فوق، أو زر «أتمتة جديدة» (New Automation) إذا كانت أول أتمتة إلك.';

  @override
  String get pcGuideMsgTriggerTitle => 'اختر «الرسالة»';

  @override
  String get pcGuideMsgTriggerBody =>
      'انزل بالقائمة لحد ما تلاقي «الرسالة» (Message) واضغط عليها.';

  @override
  String get pcGuideMsgContainsTitle => 'حدّد شو بتحتوي الرسالة';

  @override
  String get pcGuideMsgContainsBody =>
      'بـ«تحتوي الرسالة على» (Message Contains) اكتب كلمة بتطلع بكل رسائل بنكك: «JOD» إذا رسائله بالإنجليزي، أو «د.أ» إذا بالعربي. بعدين اضغط «التالي».\nبدك أكثر من كلمة؟ اعمل أتمتة لكل كلمة. لو رسالة وحدة شغّلت أتمتتين، ذمّتي بتتجاهل التكرار.';

  @override
  String get pcGuideCopyKeyword => 'انسخ كلمة والصقها هناك:';

  @override
  String pcGuideCopied(Object keyword) {
    return 'انسخت «$keyword»';
  }

  @override
  String get pcGuideRunTitle => 'خلّيها تشتغل لحالها';

  @override
  String get pcGuideRunBody =>
      'اختر «تشغيل فوراً» (Run Immediately)، وطفّي «إشعار عند التشغيل» (Notify When Run) إذا ما بدك إشعار كل مرة. بعدين «التالي».\nهالخيار بيحتاج iOS 17 أو أحدث.';

  @override
  String get pcGuideMsgActionTitle => 'أضف إجراء «سجّل رسالة دفع»';

  @override
  String get pcGuideMsgActionBody =>
      'اختر «أتمتة فارغة جديدة» (New Blank Automation) ← «إضافة إجراء» (Add Action)، ابحث عن «Thimmah» واختر «سجّل رسالة دفع».';

  @override
  String get pcGuideMsgInputTitle => 'مرّر نص الرسالة لذمّتي';

  @override
  String get pcGuideMsgInputBody =>
      'اضغط على كلمة «الرسالة» الزرقاء بالإجراء واختر «مُدخل الاختصار» (Shortcut Input). بعدين اضغط «تم» (Done) فوق.';

  @override
  String get pcGuideReadyTitle => 'جاهز!';

  @override
  String get pcGuideMsgReadyBody =>
      'من هلق، أي رسالة من البنك فيها الكلمة رح توصل لصندوق «رسائل الدفع» لحالها، وإنت بس بتأكّدها لما تفتح ذمّتي. ما في شي بينسجّل بالمال قبل تأكيدك.';

  @override
  String get pcGuidePayTriggerTitle => 'اختر «المعاملة»';

  @override
  String get pcGuidePayTriggerBody =>
      'انزل بالقائمة واختر «المعاملة» (Transaction). بتشتغل كل ما تدفع بـApple Pay من محفظة الآيفون.';

  @override
  String get pcGuidePayCardsTitle => 'اختر بطاقاتك';

  @override
  String get pcGuidePayCardsBody =>
      'من «البطاقة» (Card) اختر البطاقات اللي بدك تتبّعها، وخلّي الباقي «أي». بعدين «التالي».';

  @override
  String get pcGuidePayActionTitle => 'أضف إجراء «سجّل عملية Apple Pay»';

  @override
  String get pcGuidePayActionBody =>
      'اختر «أتمتة فارغة جديدة» (New Blank Automation) ← «إضافة إجراء» (Add Action)، ابحث عن «Thimmah» واختر «سجّل عملية Apple Pay».';

  @override
  String get pcGuidePayInputTitle => 'عبّي المبلغ والتاجر';

  @override
  String get pcGuidePayInputBody =>
      'اضغط «المبلغ» ← «مُدخل الاختصار» (Shortcut Input) ← واختر «المبلغ» (Amount). وبنفس الطريقة «التاجر» ← «التاجر» (Merchant). بعدين «تم» (Done).';

  @override
  String get pcGuidePayReadyBody =>
      'من هلق، كل دفعة بـApple Pay رح توصل لصندوق «رسائل الدفع» بالمبلغ واسم التاجر، وإنت بس بتأكّدها.';

  @override
  String get proAvailableWith => 'متاحة مع ذمّتي Pro';

  @override
  String get proFeatureOff => 'هالميزة متوقفة حالياً';

  @override
  String get proLearnMore => 'اعرف عن Pro';

  @override
  String get proWhatYouGet => 'شو بيعطيك Pro';

  @override
  String get proFreeStaysFree =>
      'المصاريف، الديون، الفواتير، الأقساط، الأهداف، والجمعيات بتضل مجانية. وبياناتك إلك، مشترك أو لا.';

  @override
  String get proPerYear => 'بالسنة';

  @override
  String get proPerMonth => 'بالشهر';

  @override
  String proMonthlyEquivalent(Object price) {
    return 'يعني $price بالشهر';
  }

  @override
  String proSave(Object percent) {
    return 'وفّر $percent%';
  }

  @override
  String proTrialFree(Object days) {
    return 'أول $days أيام مجاناً';
  }

  @override
  String proStartTrial(Object days) {
    return 'جرّب $days أيام مجاناً';
  }

  @override
  String proTermsTrial(Object days, Object price, Object period) {
    return 'أول $days أيام مجاناً، بعدها $price $period. بيتجدّد تلقائياً إلا لو ألغيت قبل الموعد بـ24 ساعة على الأقل. الإلغاء من إعدادات المتجر بأي وقت.';
  }

  @override
  String proTerms(Object price, Object period) {
    return '$price $period. بيتجدّد تلقائياً إلا لو ألغيت قبل الموعد بـ24 ساعة على الأقل. الإلغاء من إعدادات المتجر بأي وقت.';
  }

  @override
  String get proTermsLink => 'شروط الاستخدام';

  @override
  String get proPrivacyLink => 'سياسة الخصوصية';

  @override
  String get pcPasteFree => 'الصق رسالة البنك (مجاناً)';

  @override
  String get pcEmptyBodyFree =>
      'الصق أي رسالة من البنك ومنطلّعلك المبلغ والتاجر لتأكّدها.';

  @override
  String get pfCloudSyncTitle => 'المزامنة السحابية';

  @override
  String get pfCloudSyncDesc =>
      'عدّل من جهاز وشوف التعديل على باقي أجهزتك فوراً';

  @override
  String get pfMultiDeviceTitle => 'تعدّد الأجهزة';

  @override
  String get pfMultiDeviceDesc => 'نفس بياناتك على الجوال والتابلت';

  @override
  String get pfAdvancedReportsTitle => 'التقارير المتقدمة';

  @override
  String get pfAdvancedReportsDesc =>
      'تقارير شهرية وسنوية تبيّن وين راحت مصاريفك';

  @override
  String get pfPdfExportTitle => 'تقارير PDF';

  @override
  String get pfPdfExportDesc => 'صدّر كشف ذممك بملف مرتب جاهز للمشاركة';

  @override
  String get pfCsvExportTitle => 'تصدير CSV و Excel';

  @override
  String get pfCsvExportDesc => 'افتح بياناتك بأي برنامج جداول';

  @override
  String get pfAdvancedFiltersTitle => 'الوسوم والفلاتر المتقدمة';

  @override
  String get pfAdvancedFiltersDesc => 'صنّف ذممك بوسوم وابحث فيها بدقة';

  @override
  String get pfDebtPlannerTitle => 'خطة سداد الديون';

  @override
  String get pfDebtPlannerDesc =>
      'رتّب سداد ديونك واعرف كم شهر يلزمك تتخلّص منها';

  @override
  String get pfForecastingTitle => 'توقّع التدفق النقدي';

  @override
  String get pfForecastingDesc =>
      'شوف رصيدك المتوقَّع قدّام بناءً على التزاماتك المعروفة';

  @override
  String get pfNetWorthHistoryTitle => 'اتجاه صافي المركز';

  @override
  String get pfNetWorthHistoryDesc =>
      'تابع تطوّر صافي مركزك المالي شهراً بعد شهر';

  @override
  String get pfSharedThimmahTitle => 'الذمّة المشتركة';

  @override
  String get pfSharedThimmahDesc =>
      'دَين مشترك بينك وبين شخص ثاني، بتشوفوا تعديلاته سوا';

  @override
  String get pfReceiptCaptureTitle => 'مسح الفواتير';

  @override
  String get pfReceiptCaptureDesc =>
      'صوّر فاتورتك وخلّي التطبيق يقرأ التاجر والمبلغ والتاريخ تلقائياً';

  @override
  String get pfAutoCaptureTitle => 'الالتقاط التلقائي';

  @override
  String get pfAutoCaptureDesc =>
      'رسائل البنك وApple Pay بتوصل لذمّتي جاهزة، وإنت بس بتأكّد';

  @override
  String get purchasePending =>
      'الدفعة قيد الموافقة. رح يتفعّل اشتراكك لحاله لما تكتمل.';
}
