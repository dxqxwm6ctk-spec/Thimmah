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
  String get addAccount => 'إضافة حساب';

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
}
