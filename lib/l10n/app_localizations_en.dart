// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Thimmah';

  @override
  String get greeting => 'Hello 👋';

  @override
  String get homeSubtitle => 'Thimmah';

  @override
  String get netBalance => 'Net balance';

  @override
  String get netPosition => 'Net financial position';

  @override
  String get netPositionHint => 'Cash + receivables − liabilities';

  @override
  String get cashBalance => 'Cash';

  @override
  String get receivables => 'Owed to me';

  @override
  String get liabilities => 'Owed by me';

  @override
  String get owedToMe => 'Owed to me';

  @override
  String get owedByMe => 'I owe';

  @override
  String get recentTransactions => 'Recent transactions';

  @override
  String get people => 'People';

  @override
  String get peopleSubtitle => 'Track every balance';

  @override
  String get searchPeople => 'Search for a person...';

  @override
  String get all => 'All';

  @override
  String get owedToThemFilter => 'They owe me';

  @override
  String get owedByThemFilter => 'I owe them';

  @override
  String get noPeopleFound => 'No people found';

  @override
  String get statistics => 'Statistics';

  @override
  String get statisticsSubtitle => 'A clearer view of your money';

  @override
  String get settings => 'Settings';

  @override
  String get settingsSubtitle => 'Make Thimmah yours';

  @override
  String get totalDebt => 'Total debt';

  @override
  String get totalPaid => 'Total paid';

  @override
  String get remaining => 'Remaining';

  @override
  String get totalPeople => 'People';

  @override
  String get totalTransactions => 'Transactions';

  @override
  String get settledPeople => 'Settled people';

  @override
  String get balanceDistribution => 'Balance distribution';

  @override
  String get addPerson => 'Add person';

  @override
  String get editPerson => 'Edit person';

  @override
  String get personName => 'Person name';

  @override
  String get savePerson => 'Save person';

  @override
  String get addDebt => 'Add debt';

  @override
  String get registerPayment => 'Register payment';

  @override
  String get newDebt => 'New debt';

  @override
  String get payment => 'Payment';

  @override
  String get amount => 'Amount';

  @override
  String get note => 'Note';

  @override
  String get saveTransaction => 'Save transaction';

  @override
  String get debtToMe => 'They owe me';

  @override
  String get debtFromMe => 'I owe them';

  @override
  String get settled => 'Settled';

  @override
  String get transactionHistory => 'Transaction history';

  @override
  String get deletePersonTitle => 'Delete person?';

  @override
  String deletePersonMessage(Object name) {
    return '$name and all their transactions will be deleted.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get paymentSettled => 'Debt fully settled 🎉';

  @override
  String get okay => 'OK';

  @override
  String get emptyDebts => 'No debts yet';

  @override
  String get emptyDebtsHint => 'Add your first debt to start tracking.';

  @override
  String get emptyTransactions => 'No transactions yet';

  @override
  String get loadingError => 'Could not load data';

  @override
  String get retry => 'Retry';

  @override
  String get invalidName => 'Enter a person name';

  @override
  String get duplicateName => 'This person already exists';

  @override
  String get invalidAmount => 'Enter an amount greater than zero';

  @override
  String get amountExceedsRemaining =>
      'The amount exceeds the remaining balance';

  @override
  String get missingPerson => 'Person not found';

  @override
  String get darkMode => 'Dark mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get privacy => 'Privacy';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get language => 'Language';

  @override
  String get arabic => 'Arabic';

  @override
  String get english => 'English';

  @override
  String get profile => 'Profile';

  @override
  String get reminders => 'Reminders';

  @override
  String get backup => 'Backup';

  @override
  String get cloudComingSoon => 'Available with cloud accounts';

  @override
  String get dueDate => 'Due date';

  @override
  String get reminder => 'Reminder';

  @override
  String get enableReminder => 'Enable reminder';

  @override
  String get chooseDate => 'Choose date';

  @override
  String get chooseTime => 'Choose time';

  @override
  String get clearDate => 'Clear date';

  @override
  String get dueDateSaved => 'Due date saved';

  @override
  String get backupExported => 'Backup exported';

  @override
  String get backupRestored => 'Backup restored';

  @override
  String get backupReplaceWarning => 'Current data will be replaced.';

  @override
  String get money => 'Money';

  @override
  String get moneySubtitle => 'All your money in one place';

  @override
  String get exportTransactions => 'Export transactions';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportCsv => 'Export CSV';

  @override
  String get totalBalance => 'Total balance';

  @override
  String get manageDebtsAndPeople => 'Manage debts and people';

  @override
  String get categories => 'Categories';

  @override
  String get templates => 'Templates';

  @override
  String get recurringTransactions => 'Recurring';

  @override
  String get expensesTab => 'Expenses';

  @override
  String get incomeTab => 'Income';

  @override
  String get accountsTab => 'Accounts';

  @override
  String get addExpense => 'Add expense';

  @override
  String get addIncome => 'Add income';

  @override
  String get searchByNote => 'Search by note...';

  @override
  String get sort => 'Sort';

  @override
  String get sortNewestFirst => 'Newest first';

  @override
  String get sortOldestFirst => 'Oldest first';

  @override
  String get sortAmountDesc => 'Highest amount';

  @override
  String get sortAmountAsc => 'Lowest amount';

  @override
  String get expenseFallbackLabel => 'Expense';

  @override
  String get incomeFallbackLabel => 'Income';

  @override
  String get noMatchingTransactions => 'No matching transactions';

  @override
  String get addAccount => 'Add an account';

  @override
  String get reconcileAccount => 'Reconcile account';

  @override
  String get exportAccountStatement => 'Export account statement';

  @override
  String get addFirstAccount => 'Add your first account';

  @override
  String templateAdded(Object name) {
    return 'Added $name';
  }

  @override
  String reconcileTitle(Object name) {
    return 'Reconcile $name';
  }

  @override
  String recordedBalance(Object amount) {
    return 'Recorded balance: $amount';
  }

  @override
  String get actualBalance => 'Actual balance';

  @override
  String get accountAlreadyBalanced =>
      'The account is already balanced — no reconciliation needed.';

  @override
  String reconcileIncomePreview(Object amount) {
    return 'A corrective income transaction of $amount will be created';
  }

  @override
  String reconcileExpensePreview(Object amount) {
    return 'A corrective expense transaction of $amount will be created';
  }

  @override
  String get reconcileAction => 'Reconcile';

  @override
  String get enterValidBalance => 'Enter a valid balance';

  @override
  String get accountName => 'Account name';

  @override
  String get save => 'Save';

  @override
  String get noCategory => 'No category';

  @override
  String get category => 'Category';

  @override
  String get suggestedCategoryHint =>
      'Suggested based on previous transactions with the same note';

  @override
  String get transactionSaveFailed => 'Could not save the transaction';

  @override
  String get registeredAccountFallback => 'Registered account';

  @override
  String get biometricLockOn => 'Lock the app with fingerprint/Face ID';

  @override
  String get biometricLockUnavailable =>
      'Lock the app (no biometrics enrolled on this device)';

  @override
  String get auditHistory => 'Audit history';

  @override
  String get auditHistorySubtitle => 'Every change to your data, in order';

  @override
  String get registeredAccount => 'Registered account';

  @override
  String get logout => 'Log out';

  @override
  String get login => 'Log in';

  @override
  String get loginHint => 'Save your data to your account';

  @override
  String get deleteAccountPermanently => 'Delete account permanently';

  @override
  String get deleteAccountHint => 'Deletes all your app data and logs you out';

  @override
  String get deleteAccountTitle => 'Delete account';

  @override
  String get deleteAccountWarning =>
      'All your data — people, debts, and related transactions — will be permanently deleted, and you\'ll be logged out.\n\nThis cannot be undone. If you want to keep a copy, export a backup first from Settings → Backup.';

  @override
  String get continueAction => 'Continue';

  @override
  String get finalConfirmationTitle => 'Final confirmation';

  @override
  String get typeDeleteToConfirm => 'Type \"delete\" to confirm:';

  @override
  String get deleteConfirmationWord => 'delete';

  @override
  String get deleteForever => 'Delete permanently';

  @override
  String get deletingAccount => 'Deleting your account…';

  @override
  String get accountDeleted =>
      'Your data was deleted and you\'ve been logged out';

  @override
  String get accountDeleteFailed => 'Could not delete the account, try again';

  @override
  String exportedAtLabel(Object date) {
    return 'Export date: $date';
  }

  @override
  String peopleCountLabel(Object count) {
    return 'People: $count';
  }

  @override
  String debtTransactionsCountLabel(Object count) {
    return 'Debt transactions: $count';
  }

  @override
  String accountsCountLabel(Object count) {
    return 'Accounts: $count';
  }

  @override
  String financeTransactionsCountLabel(Object count) {
    return 'Finance transactions: $count';
  }

  @override
  String get plans => 'Plans';

  @override
  String get plansSubtitle => 'Plan for your commitments and goals';

  @override
  String get financialCalendar => 'Financial calendar';

  @override
  String get billsTab => 'Bills';

  @override
  String get subscriptionsTab => 'Subscriptions';

  @override
  String get budgetsTab => 'Budgets';

  @override
  String get goalsTab => 'Goals';

  @override
  String get addBill => 'Add bill';

  @override
  String get searchByBillName => 'Search by bill name...';

  @override
  String get billStatusAll => 'All';

  @override
  String get billStatusUnpaid => 'Unpaid';

  @override
  String get billStatusOverdue => 'Overdue';

  @override
  String get billStatusPaid => 'Paid';

  @override
  String billDueDateLabel(Object date) {
    return 'Due date: $date';
  }

  @override
  String get deleteBillTooltip => 'Delete bill';

  @override
  String get noMatchingBills => 'No matching bills';

  @override
  String get tryChangingSearchOrFilter => 'Try changing your search or filter.';

  @override
  String get addSubscription => 'Add subscription';

  @override
  String get searchBySubscriptionName => 'Search by subscription name...';

  @override
  String get subscriptionStatusAll => 'All';

  @override
  String get subscriptionStatusActive => 'Active';

  @override
  String get subscriptionStatusInactive => 'Inactive';

  @override
  String nextPaymentLabel(Object date) {
    return 'Next: $date';
  }

  @override
  String get deleteSubscriptionTooltip => 'Delete subscription';

  @override
  String get noMatchingSubscriptions => 'No matching subscriptions';

  @override
  String get addBudget => 'Add budget';

  @override
  String get noBudgetsYet => 'No budgets yet';

  @override
  String get addBudgetHint =>
      'Add a budget for a category to track your monthly spending on it.';

  @override
  String get addGoal => 'Add goal';

  @override
  String get editBudgetTooltip => 'Edit budget';

  @override
  String get deleteBudgetTooltip => 'Delete budget';

  @override
  String spentOfBudget(Object budget, Object spent) {
    return '$spent of $budget';
  }

  @override
  String overBudgetBy(Object amount) {
    return 'Over budget by $amount';
  }

  @override
  String budgetRemaining(Object amount) {
    return 'Remaining: $amount';
  }

  @override
  String get completeGoalAction => 'Complete';

  @override
  String goalRemaining(Object amount) {
    return 'Remaining: $amount';
  }

  @override
  String get deleteGoalAction => 'Delete goal';

  @override
  String get budgetDeleteFailed => 'Could not delete the budget';

  @override
  String get billDeleteFailed => 'Could not delete the bill';

  @override
  String get subscriptionDeleteFailed => 'Could not delete the subscription';

  @override
  String get goalDeleteFailed => 'Could not delete the goal';

  @override
  String get goalCompleteFailed => 'Could not complete the goal';

  @override
  String get addAccountFirst => 'Add an account first';

  @override
  String get addBillTitle => 'Add bill';

  @override
  String get editBillTitle => 'Edit bill';

  @override
  String get nameLabel => 'Name';

  @override
  String get billPaidToggle => 'Paid';

  @override
  String get enableReminderToggle => 'Enable reminder';

  @override
  String get chooseReminderTime => 'Choose reminder time';

  @override
  String get enterAmountGreaterThanZero => 'Enter an amount greater than zero';

  @override
  String get chooseReminderTimeValidation => 'Choose a reminder time';

  @override
  String get monthlyAmount => 'Monthly amount';

  @override
  String get subscriptionSaveFailed => 'Could not save the subscription';

  @override
  String get targetAmount => 'Target amount';

  @override
  String get goalSaveFailed => 'Could not save the goal';

  @override
  String get categoryLabel => 'Category';

  @override
  String get enterCategoryName => 'Enter a category name';

  @override
  String get budgetSaveFailed => 'Could not save the budget';

  @override
  String get editBudgetTitle => 'Edit budget';

  @override
  String get budgetUpdateFailed => 'Could not update the budget';

  @override
  String get noUpcomingCommitments =>
      'No upcoming financial commitments right now.';

  @override
  String get overdueBadge => 'Overdue';

  @override
  String get todayBadge => 'Today';

  @override
  String get billLabel => 'Bill';

  @override
  String get subscriptionLabel => 'Subscription';

  @override
  String get debtDueLabel => 'Debt due date';

  @override
  String get guestReminderTitle => 'Your data is only saved on this device';

  @override
  String get guestReminderBody =>
      'Sign in to keep your information and debts safe, and access them from any device.';

  @override
  String get guestReminderAction => 'Sign in';

  @override
  String get splashTagline => 'Know who owes you and who you owe';

  @override
  String get sectionAccount => 'Account';

  @override
  String get sectionBusiness => 'Business';

  @override
  String get sectionSecurity => 'Security & privacy';

  @override
  String get sectionData => 'Data';

  @override
  String get sectionFeatures => 'Features';

  @override
  String get sectionAppearance => 'Appearance';

  @override
  String get sectionDangerZone => 'Danger zone';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get profileHint => 'Your name, photo and details';

  @override
  String get remindersHint => 'When to notify you before a due date';

  @override
  String get hideAmountsHint => 'Instantly hide every amount from passing eyes';

  @override
  String get biometricLockTitle => 'Biometric lock';

  @override
  String get backupHint => 'Export a full copy or import one';

  @override
  String get guestAccountTitle => 'Browsing as a guest';

  @override
  String get switchToBusinessTitle => 'Switch to a business account';

  @override
  String get switchToIndividualTitle => 'Switch to an individual account';

  @override
  String get switchAccountModeHint =>
      'Your data in the other mode stays saved — switching deletes nothing.';

  @override
  String get sharedDebtTitle => 'Shared debts';

  @override
  String get sharedDebtHint => 'Debts shared between you and other people';

  @override
  String get storageLocationTitle => 'Where your data is stored';

  @override
  String get storageLocationHint =>
      'Choose whether your data syncs with your account and appears on every device you sign in to, or stays local to this device only.';

  @override
  String get storageCloudUnavailable =>
      'Cloud sync is not available in this release yet.';

  @override
  String get storageSyncTitle => 'Sync with my account';

  @override
  String get storageSyncHint =>
      'Your data is saved to and read from your cloud account — the same on every device.';

  @override
  String get storageLocalTitle => 'This device only';

  @override
  String get storageLocalHint =>
      'Your data stays on this device only, even while you are signed in.';

  @override
  String get storageSyncing => 'Syncing…';

  @override
  String get storageSyncNow => 'Sync now';

  @override
  String get storageSyncSuccess => 'Synced successfully';

  @override
  String storageSyncFailed(String error) {
    return 'Sync failed, please try again ($error)';
  }

  @override
  String get welcomeFirstRun => 'Welcome';

  @override
  String greetingNamed(String name) {
    return 'Hi $name 👋';
  }

  @override
  String get notificationsTooltip => 'Notifications';

  @override
  String get startHere => 'Start here';

  @override
  String get startHereHint => 'Two steps, under a minute.';

  @override
  String get addFirstPerson => 'Add your first person';

  @override
  String get addFirstPersonHint =>
      'Record a loan or a debt between you and someone.';

  @override
  String get addAccountHint => 'Cash or bank, to track income and expenses.';

  @override
  String get amountsHiddenHint =>
      'Amounts are hidden — tap the eye to show them.';

  @override
  String get netPositionFirstRunHint =>
      'This number fills in as soon as you add your first person or account.';

  @override
  String auditPersonCreated(String name) {
    return 'Person added: $name';
  }

  @override
  String auditPersonRenamed(String from, String to) {
    return 'Person renamed: $from → $to';
  }

  @override
  String auditPersonDeleted(String name) {
    return 'Person deleted: $name';
  }

  @override
  String auditDebtCreated(String name, String direction) {
    return 'New debt $direction: $name';
  }

  @override
  String auditPaymentRecorded(String name) {
    return 'Payment: $name';
  }

  @override
  String auditDebtSettled(String name) {
    return 'Fully settled: $name';
  }

  @override
  String auditAccountCreated(String name) {
    return 'Account added: $name';
  }

  @override
  String auditTransactionCreated(String type, String amount) {
    return '$type transaction: $amount';
  }

  @override
  String auditTransactionUpdated(String from, String to) {
    return 'Transaction edited: $from → $to';
  }

  @override
  String auditTransactionDeleted(String amount) {
    return 'Transaction deleted: $amount';
  }

  @override
  String auditRecurringCreated(String name) {
    return 'New recurring rule: $name';
  }

  @override
  String auditRecurringDeleted(String name) {
    return 'Recurring rule deleted: $name';
  }

  @override
  String get receiptArchive => 'Receipt archive';

  @override
  String get captureReceipt => 'Capture receipt';

  @override
  String get monthlyBurden => 'Monthly burden';

  @override
  String get yearlyBurden => 'Yearly burden';

  @override
  String get repaymentPlanTooltip => 'Debt repayment plan';

  @override
  String get exportTooltip => 'Export';

  @override
  String get shareDebtTooltip => 'Share this debt';

  @override
  String get loadFailed => 'Could not load data';

  @override
  String get currencySuffix => 'JOD';

  @override
  String get personNameHint => 'e.g. Ahmad';

  @override
  String get initialsHint => 'First two letters of the name';

  @override
  String get auditHistoryEmpty =>
      'No audit entries yet — every change to your data will show up here.';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get unknownDate => 'Unknown';

  @override
  String get txTypeIncome => 'Income';

  @override
  String get txTypeExpense => 'Expense';

  @override
  String get txTypeTransfer => 'Transfer';

  @override
  String get txTypeDebt => 'Debt';

  @override
  String get txTypePayment => 'Payment';

  @override
  String get directionOwedToMe => 'owed to me';

  @override
  String get directionOwedByMe => 'owed by me';

  @override
  String get thisMonth => 'This month';

  @override
  String get income => 'Income';

  @override
  String get expenses => 'Expenses';

  @override
  String get netFlow => 'Net';

  @override
  String get aboutSection => 'About';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutDeveloper => 'Developed by';

  @override
  String aboutCopyright(String year, String developer) {
    return '© $year $developer — All rights reserved.';
  }

  @override
  String developedBy(String developer) {
    return 'Developed by $developer';
  }

  @override
  String get platformCash => 'Cash';

  @override
  String get platformPeople => 'People';

  @override
  String get platformPlans => 'Plans';

  @override
  String get platformInvoices => 'Invoices';

  @override
  String get platformSavings => 'Savings';

  @override
  String get platformTransfers => 'Transfers';

  @override
  String get platformBudget => 'Budget';

  @override
  String get platformSubscriptions => 'Subscriptions';

  @override
  String get platformWallet => 'Wallet';

  @override
  String get platformReports => 'Reports';

  @override
  String get platformDebts => 'Debts';

  @override
  String get platformGoals => 'Goals';

  @override
  String get platformReceipts => 'Receipts';

  @override
  String get platformReminders => 'Reminders';

  @override
  String get platformAccounts => 'Accounts';

  @override
  String get onbNext => 'Next';

  @override
  String get onbStart => 'Get started';

  @override
  String get onbHeadline1 => 'Everything you own and owe, in one number.';

  @override
  String get onbPeopleTitle => 'People';

  @override
  String get onbPeopleBody => 'Track who owes you and who you owe, in detail.';

  @override
  String get onbMoneyTitle => 'Money';

  @override
  String get onbMoneyBody => 'Your expenses, income and accounts in one place.';

  @override
  String get onbPlansTitle => 'Plans';

  @override
  String get onbPlansBody =>
      'Bills, subscriptions, budgets and goals — all scheduled.';

  @override
  String get onbHeadline2 => 'Debts between people\ndeserve their own ledger.';

  @override
  String get onbBody2 =>
      'A loan to a friend, a share of rent, money from family — each is recorded under the person, not as a passing expense.';

  @override
  String get onbRemindersTitle => 'Reminders';

  @override
  String get onbRemindersBody =>
      'Reminders before the due date, for you and for them.';

  @override
  String get onbFullLogTitle => 'Full history';

  @override
  String get onbFullLogBody =>
      'Every payment is recorded, right through to full settlement.';

  @override
  String get onbSampleName1 => 'Rami Miqdadi';

  @override
  String get onbSampleOwesYou => 'Owes you';

  @override
  String get onbSampleName2 => 'Lina Khoury';

  @override
  String get onbSampleYouOwe => 'You owe';

  @override
  String get onbHeadline3 => 'Your data\nstays with you.';

  @override
  String get onbBody3 =>
      'Thimmah works fully without an account. Signing in is optional, and its only benefit is syncing across your devices.';

  @override
  String get onbPrivacy1 => 'Everything is saved on your device first.';

  @override
  String get onbPrivacy2 =>
      'Biometric lock, and instant hiding of every amount.';

  @override
  String get onbPrivacy3 => 'Export a full copy at any time.';

  @override
  String get onbCashInAccounts => 'Cash in your accounts';

  @override
  String get onbPlusOwedToYou => '+ Owed to you';

  @override
  String get onbMinusYouOwe => '− You owe';

  @override
  String get onbNetPosition => 'Net position';

  @override
  String get onbStepOneOfThree => 'Step 1 of 3';

  @override
  String get onbHowWillYouUse => 'How will you use Thimmah?';

  @override
  String get onbChangeLater => 'You can change this later in Settings.';

  @override
  String get onbIndividualTitle => 'Individual account';

  @override
  String get onbIndividualBody =>
      'To track your expenses, and debts between you and people you know — a loan, a share of rent.';

  @override
  String get onbTagPeople => 'People';

  @override
  String get onbTagExpenses => 'Expenses';

  @override
  String get onbTagBudgets => 'Budgets';

  @override
  String get onbBusinessTitle => 'Business account';

  @override
  String get onbBusinessBody =>
      'To manage customer and supplier balances, tax invoices, and your team.';

  @override
  String get onbTagCustomers => 'Customers & suppliers';

  @override
  String get onbTagTaxInvoices => 'Tax invoices';

  @override
  String get onbTagTeam => 'Team & permissions';

  @override
  String get onbContinue => 'Continue';

  @override
  String get insightsTitle => 'Insights';

  @override
  String get insightsSubtitle => 'Where your money goes';

  @override
  String get cashFlowForecast => 'Cash flow forecast';

  @override
  String get monthlyReport => 'Monthly report';

  @override
  String get insightsLoadFailed => 'Could not load insights';

  @override
  String get netPositionTrend => 'Net position trend';

  @override
  String lastNMonths(String count) {
    return 'Last $count months';
  }

  @override
  String get expensesByCategory => 'Expenses by category';

  @override
  String get subscriptionBurden => 'Subscription burden';

  @override
  String monthlyYearlyCost(String monthly, String yearly) {
    return '$monthly monthly • $yearly yearly';
  }

  @override
  String get upcomingBillsTitle => 'You have upcoming bills';

  @override
  String get upcomingBillsBody =>
      'Review your commitments before they are due.';

  @override
  String monthlySubsTitle(String amount) {
    return 'Your monthly subscriptions $amount';
  }

  @override
  String get monthlySubsBody => 'Keep an eye on recurring commitments.';

  @override
  String get insightsEmptyHint =>
      'Add income or an expense to start seeing useful insights.';

  @override
  String get financialHealth => 'Financial health';

  @override
  String get healthGood => 'Good';

  @override
  String get healthNeedsAttention => 'Needs attention';

  @override
  String get healthDisclaimer =>
      'An approximate indicator based on your income, expenses, upcoming commitments, debt position, and how closely you follow your budgets and goals — not an objective assessment of your finances.';

  @override
  String get sharedDebts => 'Shared debts';

  @override
  String get sharedDebtNeedsAuth =>
      'Shared debts require signing in with cloud sync enabled.';

  @override
  String get incomingInvites => 'Incoming invites';

  @override
  String get yourSharedDebts => 'Your shared debts';

  @override
  String get noSharedDebtsYet =>
      'No shared debts yet. Share a debt from any person\'s details in your ledger.';

  @override
  String get shareDebtInvite => 'Debt sharing invite';

  @override
  String inviteFrom(String name) {
    return 'Invite from $name';
  }

  @override
  String get sharedDebtScopeNote =>
      'Only this debt and its payment history will be shared — the rest of your financial data stays private.';

  @override
  String get decline => 'Decline';

  @override
  String get accept => 'Accept';

  @override
  String get acceptInviteFailed =>
      'Could not accept the invite, please try again';

  @override
  String get awaitingInviteAcceptance => 'Awaiting invite acceptance';

  @override
  String remainingAmount(String amount) {
    return 'Remaining: $amount';
  }

  @override
  String get notifications => 'Notifications';

  @override
  String get noNotificationsYet =>
      'No notifications yet. Any shared-debt invite you receive or respond to will show up here.';

  @override
  String notifInviteReceived(String suffix) {
    return 'Debt sharing invite$suffix';
  }

  @override
  String notifInviteAccepted(String suffix) {
    return 'Your debt sharing invite was accepted$suffix';
  }

  @override
  String notifInviteDeclined(String suffix) {
    return 'Your debt sharing invite was declined$suffix';
  }

  @override
  String get authTagline => 'Sign in to keep your data safe';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithoutAccount => 'Continue without an account';

  @override
  String get guestDataNote =>
      'Your data stays on this device only until you sign in';

  @override
  String get companyProfile => 'Business profile';

  @override
  String get addTaxId => 'Add tax ID';

  @override
  String taxIdLabel(String id) {
    return 'Tax ID: $id';
  }

  @override
  String get teamAndPermissions => 'Team & permissions';

  @override
  String get taxAndCurrency => 'Tax & currency';

  @override
  String get invoiceNumbering => 'Invoice numbering & template';

  @override
  String get switchModeKeepsData =>
      'Your business data stays saved — you can switch back any time without losing anything.';

  @override
  String get switchAction => 'Switch';

  @override
  String deleteCountsWarning(String people, String transactions) {
    return '$people people and $transactions transactions will be deleted. This cannot be undone.';
  }

  @override
  String get searchByMerchant => 'Search by merchant';

  @override
  String get captureAction => 'Capture';

  @override
  String get receiptsLoadFailed => 'Could not load receipts';

  @override
  String get unlinkedFilter => 'Unlinked';

  @override
  String receiptsThisMonth(String count) {
    return '$count receipts this month';
  }

  @override
  String get noReceiptsYet => 'No captured receipts yet';

  @override
  String get noReceiptsHint =>
      'Capture your first receipt and let the app read it for you.';

  @override
  String get proTitle => 'Thimmah Pro';

  @override
  String get proBrand => 'Thimmah Pro';

  @override
  String get subsUnavailable =>
      'Subscriptions are not available right now. Check your RevenueCat setup and rebuild the app.';

  @override
  String get subActivated => 'Your subscription is active — thank you';

  @override
  String get purchaseFailed =>
      'Could not complete the purchase, please try again';

  @override
  String get subRestored => 'Your subscription was restored';

  @override
  String get noPriorSub =>
      'We couldn\'t find a previous subscription on this account';

  @override
  String get proTagline => 'Your data saved and synced across all your devices';

  @override
  String get subscribeNow => 'Subscribe now';

  @override
  String get restorePurchases => 'Restore purchases';

  @override
  String get renewalCancelled =>
      'Renewal cancelled. Your subscription stays active until the end of the period, and your data stays saved afterwards.';

  @override
  String get manageSubscription => 'Manage subscription';

  @override
  String get manageSubHint =>
      'Including changing your plan, cancelling, and contacting support';

  @override
  String get planLifetime => 'Lifetime';

  @override
  String get planYearly => 'Yearly plan';

  @override
  String get planMonthly => 'Monthly plan';

  @override
  String get planPro => 'Pro plan';

  @override
  String get statusTrial => 'Trial';

  @override
  String get statusActive => 'Active';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get renewsOn => 'Renews on';

  @override
  String get yourUsage => 'Your usage';

  @override
  String get invoicesThisMonth => 'receipts this month';

  @override
  String get totalArchivedInvoices => 'Total archived receipts';

  @override
  String get invoiceHistory => 'Receipt history';

  @override
  String get receivablesTitle => 'Balances';

  @override
  String get customersAndSuppliers => 'Customers & suppliers';

  @override
  String get agingReport => 'Aging report';

  @override
  String get customersTab => 'Customers';

  @override
  String get suppliersTab => 'Suppliers';

  @override
  String get searchByName => 'Search by name';

  @override
  String get filterOverdue => 'Overdue';

  @override
  String get filterSettledF => 'Settled';

  @override
  String get noCustomersYet => 'No customers yet';

  @override
  String get noSuppliersYet => 'No suppliers yet';

  @override
  String get noInvoicesYet => 'No invoices yet';

  @override
  String invCountOverdue(String count, String days) {
    return '$count invoices • $days days overdue';
  }

  @override
  String invCountSettled(String count) {
    return '$count invoices • settled';
  }

  @override
  String invCountDue(String count, String date) {
    return '$count invoices • due $date';
  }

  @override
  String invCount(String count) {
    return '$count invoices';
  }

  @override
  String get invoicesTitle => 'Invoices';

  @override
  String get allCompanyInvoices => 'All business invoices';

  @override
  String get filterDrafts => 'Drafts';

  @override
  String get filterOpen => 'Open';

  @override
  String get filterPaid => 'Paid';

  @override
  String get noInvoicesForFilter => 'No invoices match this filter';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusOpen => 'Open';

  @override
  String statusOverdueDays(String days) {
    return '$days days overdue';
  }

  @override
  String get newInvoice => 'New invoice';

  @override
  String get myCompany => 'My business';

  @override
  String get homeTab => 'Home';

  @override
  String get businessLabel => 'Business';

  @override
  String get debitLabel => 'Receivable';

  @override
  String get creditLabel => 'Payable';

  @override
  String get latestInvoices => 'Latest invoices';

  @override
  String get noInvoicesHint =>
      'No invoices yet — create your first one with the button below.';

  @override
  String get companyNetPosition => 'Business net position';

  @override
  String get companyNetHint =>
      'Cash, plus customer balances, minus supplier balances.';

  @override
  String overdueInvoicesValue(String count, String amount) {
    return '$count overdue invoices worth $amount';
  }

  @override
  String get viewReport => 'View report';

  @override
  String get showArchivedCategories => 'Show archived categories';

  @override
  String get noCategoriesYet => 'No categories yet — add your first one.';

  @override
  String get editAction => 'Edit';

  @override
  String get archiveAction => 'Archive';

  @override
  String get unarchiveAction => 'Unarchive';

  @override
  String get addCategory => 'Add category';

  @override
  String get editCategory => 'Edit category';

  @override
  String get typeExpense => 'Expense';

  @override
  String get typeIncome => 'Income';

  @override
  String get typeBoth => 'Both';

  @override
  String get typeIncomeExpense => 'Income & expense';

  @override
  String get noTemplatesYet =>
      'No templates yet — add one for a recurring transaction to create it in a single tap.';

  @override
  String get deleteTemplate => 'Delete template';

  @override
  String get addTemplate => 'Add template';

  @override
  String get templateName => 'Template name';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get enterAmountAboveZero => 'Enter an amount greater than zero';

  @override
  String get forecastFailed => 'Could not build the forecast';

  @override
  String get forecastDisclaimer =>
      'This is an estimate only, based on your current balance and known commitments (unpaid bills, active subscriptions, recurring transactions). It excludes any unexpected income or expense, and is not a guarantee of what will actually happen.';

  @override
  String get days30 => '30 days';

  @override
  String get days60 => '60 days';

  @override
  String get days90 => '90 days';

  @override
  String get projectedBalance => 'Projected balance';

  @override
  String get currentBalance => 'Current balance';

  @override
  String projectedAfterDays(String days) {
    return 'Projected balance after $days days';
  }

  @override
  String get balanceMayGoNegative => 'Balance is projected to go negative';

  @override
  String negativeBalanceHint(String date) {
    return 'Based on your current commitments, your balance may fall below zero on $date.';
  }

  @override
  String get noCommitmentsInPeriod => 'No known commitments in this period.';

  @override
  String get expectedCommitments => 'Expected commitments';
}
