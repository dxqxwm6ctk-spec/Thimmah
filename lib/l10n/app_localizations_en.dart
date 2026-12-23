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
  String get profileScreenTitle => 'Profile';

  @override
  String get profilePhotoHint => 'Tap to change photo';

  @override
  String get profileNameLabel => 'Name';

  @override
  String get profileNameHint => 'Enter your name';

  @override
  String get profilePhoneLabel => 'Phone number';

  @override
  String get profilePhoneHint => 'e.g. 0790000000';

  @override
  String get profileEmailLabel => 'Email';

  @override
  String get profileEmailReadOnlyHint =>
      'Linked to your sign-in account, cannot be changed here';

  @override
  String get profileSaveAction => 'Save';

  @override
  String get profileSavedMessage => 'Profile saved';

  @override
  String get profileSaveFailedMessage =>
      'Could not save profile, please try again';

  @override
  String get profilePhotoUploadFailedMessage =>
      'Could not upload photo, please try again';

  @override
  String get profileNameRequiredMessage => 'Name is required';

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
  String get savingsCircles => 'Savings circles';

  @override
  String get savingsCircleLabel => 'Savings circle';

  @override
  String get calendarExpenseLabel => 'Expense';

  @override
  String get calendarIncomeLabel => 'Income';

  @override
  String get calendarPaidBadge => 'Paid';

  @override
  String get calendarDayEmpty => 'Nothing on this day';

  @override
  String get calendarMonthSpent => 'Spent';

  @override
  String get calendarMonthEarned => 'Earned';

  @override
  String get calendarMonthUpcoming => 'Upcoming';

  @override
  String get paymentMessages => 'Payment messages';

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
  String get authTagline => 'Your debts, rent, and shared spaces';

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
      'Subscriptions are not available right now. Check your connection and try again shortly.';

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
  String get proTagline =>
      'Money on autopilot: automatic capture, reports and planning ahead';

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
  String get renewsOn => 'Current period ends';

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

  @override
  String get reconcileBalanceTitle => 'Reconcile Balance';

  @override
  String get selectAccount => 'Select Account';

  @override
  String get recordedBalanceLabel => 'Recorded Balance';

  @override
  String get actualBalanceLabel => 'Actual Balance';

  @override
  String get reconcileIncomeAdjustment => 'Adjustment (+) Income';

  @override
  String get reconcileExpenseAdjustment => 'Adjustment (-) Expense';

  @override
  String reconcileAdjustmentDetails(String amount) {
    return 'A reconciliation entry of $amount will be created';
  }

  @override
  String get reconciliationSuccessMessage => 'Balance reconciled successfully';

  @override
  String get confirmReconciliationButton => 'Confirm Reconciliation';

  @override
  String get noAccountsYet => 'No accounts added yet';

  @override
  String get addExpenseSheetTitle => 'New Expense';

  @override
  String get deleteAccountConfirmTitle => 'Delete Account Permanently';

  @override
  String get deleteAccountTypeConfirmHint => 'Type «حذف» to confirm';

  @override
  String get confirmDeleteForever => 'Permanently Delete Account';

  @override
  String rentInDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'In $count days',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String rentDaysLate(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days late',
      one: '1 day late',
    );
    return '$_temp0';
  }

  @override
  String rentMonthsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String rentPaymentsCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count payments',
      one: '1 payment',
    );
    return '$_temp0';
  }

  @override
  String get rentPropertyApartment => 'Apartment';

  @override
  String get rentPropertyHouse => 'House';

  @override
  String get rentPropertyOffice => 'Office';

  @override
  String get rentPropertyShop => 'Shop';

  @override
  String get rentPropertyOther => 'Other';

  @override
  String get rentMethodCash => 'Cash';

  @override
  String get rentMethodBankTransfer => 'Bank transfer';

  @override
  String get rentMethodCheque => 'Cheque';

  @override
  String get rentStatusPaidShort => 'Paid ✓';

  @override
  String get rentStatusAwaiting => 'Awaiting confirmation';

  @override
  String get rentStatusUpcoming => 'Upcoming';

  @override
  String rentLinePaid(String date) {
    return 'Paid · $date';
  }

  @override
  String rentLineAwaitingLandlord(String date) {
    return 'Awaiting landlord · $date';
  }

  @override
  String rentLineDueSoon(String date) {
    return 'Due soon · $date';
  }

  @override
  String rentLineUpcoming(String date) {
    return 'Upcoming · $date';
  }

  @override
  String get rentOptional => 'optional';

  @override
  String get rentGenericError => 'Something went wrong, please try again';

  @override
  String get rentTitle => 'Rent';

  @override
  String get rentHaveInviteCode => 'I have an invite code';

  @override
  String get rentNew => 'New rent';

  @override
  String get rentEmptyTitle => 'Add your first rent';

  @override
  String get rentEmptyBody =>
      'We work out the monthly payments and remind you before each one.';

  @override
  String get rentAdd => 'Add rent';

  @override
  String get rentHaveLandlordCode => 'Got an invite code from your landlord?';

  @override
  String get rentLandlordQuestion => 'Landlord?';

  @override
  String get rentLandlordPitch =>
      'Track your properties, who paid and who is late. Payments go into Money as income.';

  @override
  String get rentTenantQuestion => 'Tenant?';

  @override
  String get rentTenantPitch =>
      'Never miss a due date and keep a receipt for every month. Payments go in as expenses.';

  @override
  String get rentThisMonthLandlord => 'Rent this month';

  @override
  String get rentThisMonthTenant => 'Your rent this month';

  @override
  String get rentCountProperties => 'properties';

  @override
  String get rentCountContracts => 'contracts';

  @override
  String get rentCountTenants => 'tenants';

  @override
  String get rentPaidTile => 'Paid';

  @override
  String get rentDueTile => 'Due';

  @override
  String get rentLateTile => 'Late';

  @override
  String get rentSearchHint => 'Search by tenant or property';

  @override
  String get rentFilterAll => 'All';

  @override
  String get rentFilterPaid => 'Paid';

  @override
  String get rentFilterDue => 'Due';

  @override
  String get rentFilterLate => 'Late';

  @override
  String get rentFilterUpcoming => 'Upcoming';

  @override
  String get rentNoMatches => 'No matching contracts';

  @override
  String rentDueDayShort(String day) {
    return 'Day $day';
  }

  @override
  String get rentRoleTenant => 'Tenant';

  @override
  String get rentEnded => 'Ended';

  @override
  String get rentWhoAreYou => 'What is your role in this contract?';

  @override
  String get rentIAmLandlord => 'I\'m the landlord';

  @override
  String get rentIAmLandlordHint => 'I receive the rent — recorded as income';

  @override
  String get rentIAmTenant => 'I\'m the tenant';

  @override
  String get rentIAmTenantHint => 'I pay the rent — recorded as an expense';

  @override
  String get rentContinue => 'Continue';

  @override
  String get rentTheTenant => 'Tenant';

  @override
  String get rentTheLandlord => 'Landlord';

  @override
  String get rentEditContract => 'Edit contract';

  @override
  String rentStepOf(String step, String total) {
    return 'Step $step of $total';
  }

  @override
  String get rentNextContractDetails => 'Next: contract details';

  @override
  String get rentSaveChanges => 'Save changes';

  @override
  String get rentSave => 'Save rent';

  @override
  String get rentPropertyAndTenant => 'Property & tenant';

  @override
  String get rentPropertyAndLandlord => 'Property & landlord';

  @override
  String get rentPropertyName => 'Property name';

  @override
  String get rentPropertyNameHint => 'e.g. Abdoun apartment';

  @override
  String get rentPropertyType => 'Type';

  @override
  String get rentAddress => 'Address';

  @override
  String get rentAddressHint => 'Area, street';

  @override
  String get rentUnit => 'Unit';

  @override
  String get rentUnitHint => '4B';

  @override
  String get rentPropertyPhoto => 'Property photo';

  @override
  String get rentAdded => 'added';

  @override
  String get rentFromContacts => 'From contacts';

  @override
  String get rentName => 'Name';

  @override
  String get rentTenantNameHint => 'Tenant\'s name';

  @override
  String get rentLandlordNameHint => 'Landlord\'s name';

  @override
  String get rentPhone => 'Phone number';

  @override
  String get rentContractDetails => 'Contract details';

  @override
  String get rentMonthlyExpected => 'Expected monthly rent';

  @override
  String get rentMonthly => 'Monthly rent';

  @override
  String get rentStartDate => 'Start date';

  @override
  String get rentEndDate => 'End date';

  @override
  String get rentDueDate => 'Due date';

  @override
  String rentDueDayOfMonth(String day) {
    return 'Day $day of the month';
  }

  @override
  String get rentDeposit => 'Deposit';

  @override
  String get rentAmountType => 'Rent amount';

  @override
  String get rentVariable => 'Variable';

  @override
  String get rentFixed => 'Fixed';

  @override
  String get rentAttachContract => 'Attach contract';

  @override
  String get rentImageOrPdf => 'image or PDF';

  @override
  String get rentScheduleWillCreate => 'We will create ';

  @override
  String get rentScheduleWillBecome => 'The schedule will have ';

  @override
  String rentScheduleAmount(String amount) {
    return ' of $amount';
  }

  @override
  String rentScheduleRange(String from, String to) {
    return ', from $from to $to.';
  }

  @override
  String get rentScheduleVariableHint =>
      ' You can adjust the amount when recording each payment.';

  @override
  String get rentPhoneContacts => 'Phone contacts';

  @override
  String get rentFromPeople => 'From People in Thimmah';

  @override
  String get rentContactsFailed => 'Couldn\'t open contacts';

  @override
  String get rentNoPeopleYet => 'No one in your People list yet';

  @override
  String get rentEnterPropertyName => 'Enter the property name';

  @override
  String get rentEnterMonthly => 'Enter the monthly rent';

  @override
  String get rentNotFound => 'Contract not found';

  @override
  String get rentSharing => 'Sharing';

  @override
  String get rentShareWithTenant => 'Share with tenant';

  @override
  String get rentReminders => 'Reminders';

  @override
  String get rentProposeRenewal => 'Propose renewal';

  @override
  String get rentDepositSettlement => 'Deposit settlement';

  @override
  String get rentEndContract => 'End contract';

  @override
  String get rentDeleteContract => 'Delete contract';

  @override
  String get rentEndedSettled =>
      'The contract ended and the deposit was settled.';

  @override
  String get rentEndedNote => 'This contract has ended.';

  @override
  String get rentRecordPayment => 'Record payment';

  @override
  String get rentIPaid => 'I paid the rent';

  @override
  String rentTenantExpenseNote(String category) {
    return 'Each payment is recorded as an expense under “$category”.';
  }

  @override
  String get rentPayments => 'Payments';

  @override
  String rentPaidOf(String paid, String total) {
    return '$paid of $total paid';
  }

  @override
  String get rentSharedActivity => 'Shared activity';

  @override
  String get rentVisibleToBoth => 'Both sides see this';

  @override
  String rentTenantLabel(String name) {
    return 'Tenant: $name';
  }

  @override
  String rentUnitLabel(String unit) {
    return 'Unit $unit';
  }

  @override
  String rentLandlordLabel(String name) {
    return 'Landlord: $name';
  }

  @override
  String rentLinkedWith(String name) {
    return 'Linked with $name';
  }

  @override
  String get rentNextPayment => 'Next payment';

  @override
  String get rentYourNextRent => 'Your next rent';

  @override
  String get rentDuration => 'Duration';

  @override
  String get rentEnds => 'Ends';

  @override
  String rentPaidInYear(String year) {
    return 'Paid in $year';
  }

  @override
  String get rentContractEnds => 'Contract ends';

  @override
  String get rentShowLess => 'Show less';

  @override
  String get rentShowFullHistory => 'Show full history';

  @override
  String rentFlaggedBy(String name) {
    return '$name asked for a correction';
  }

  @override
  String get rentInviteExpired => 'The invite expired';

  @override
  String get rentAwaitingAcceptance => 'Waiting for the invite to be accepted';

  @override
  String get rentSendNewInviteHint =>
      'Send a new invite so the tenant can link the contract.';

  @override
  String rentInviteCodeLabel(String code) {
    return 'Invite code: $code';
  }

  @override
  String get rentSendNewInvite => 'Send a new invite';

  @override
  String get rentResend => 'Resend';

  @override
  String rentReference(String ref) {
    return 'Ref $ref';
  }

  @override
  String get rentAwaitingYourConfirmation => 'Waiting for your confirmation';

  @override
  String get rentProofAttached => 'Transfer proof attached';

  @override
  String get rentView => 'View';

  @override
  String get rentConfirmReceipt => 'Confirm receipt';

  @override
  String get rentNotReceived => 'Didn\'t get it';

  @override
  String rentRenewalOfferFrom(String name) {
    return 'Renewal offer from $name';
  }

  @override
  String get rentDepositReady => 'Deposit settlement is ready';

  @override
  String rentPerMonth(String amount) {
    return '$amount per month';
  }

  @override
  String get rentReviewDeductions =>
      'Review the deductions, then approve or object';

  @override
  String get rentYou => 'You';

  @override
  String rentActLinked(String name) {
    return '$name accepted the invite and linked the contract';
  }

  @override
  String rentActProofSent(String month, String name) {
    return '$name sent proof of paying $month';
  }

  @override
  String rentActReported(String month, String name) {
    return '$name reported paying $month';
  }

  @override
  String rentActReceiptSent(String month) {
    return '$month receipt sent automatically';
  }

  @override
  String rentActConfirmed(String month, String name) {
    return '$name confirmed the $month payment';
  }

  @override
  String rentActRejected(String month, String name) {
    return '$name: the $month payment didn\'t arrive';
  }

  @override
  String rentActMaintenance(String name) {
    return '$name sent a maintenance request';
  }

  @override
  String rentActPostpone(String month, String name) {
    return '$name asked to postpone the $month payment';
  }

  @override
  String rentActRenewal(String name) {
    return '$name proposed a renewal';
  }

  @override
  String rentActDeposit(String name) {
    return '$name sent the deposit settlement';
  }

  @override
  String rentActOther(String name) {
    return '$name sent a request';
  }

  @override
  String get rentOutRenewalAccepted => 'Renewal accepted';

  @override
  String get rentOutDepositSettled => 'Deposit settled';

  @override
  String get rentOutAccepted => 'Request accepted';

  @override
  String get rentOutRejected => 'Request declined';

  @override
  String get rentOutDone => 'Request completed';

  @override
  String get rentOutUpdated => 'Request updated';

  @override
  String get rentNoActivity => 'No activity yet.';

  @override
  String get rentOpenRequests => 'Open requests';

  @override
  String get rentRequests => 'Requests';

  @override
  String get rentContractFile => 'Contract file';

  @override
  String rentContractShareText(String property) {
    return '$property contract';
  }

  @override
  String get rentOpen => 'Open';

  @override
  String get rentRevertTitle => 'Undo this payment?';

  @override
  String rentRevertBody(String month) {
    return 'The $month transaction will also be removed from Money.';
  }

  @override
  String get rentCancel => 'Cancel';

  @override
  String get rentRevertAction => 'Undo payment';

  @override
  String get rentDeleteTitle => 'Delete this contract?';

  @override
  String get rentDeleteBody =>
      'Recorded payments stay in Money; only the contract and its schedule are deleted.';

  @override
  String get rentDelete => 'Delete';

  @override
  String get rentJustNow => 'Just now';

  @override
  String rentMinutesAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String rentHoursAgo(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours ago',
      one: '1 hour ago',
    );
    return '$_temp0';
  }

  @override
  String rentTodayAt(String time) {
    return 'Today · $time';
  }

  @override
  String get rentImageLoadFailed => 'Couldn\'t load the image';

  @override
  String rentReportSent(String name) {
    return 'Sent to $name';
  }

  @override
  String get rentRecordRentPayment => 'Record rent payment';

  @override
  String get rentAmountReceived => 'Amount received';

  @override
  String get rentAmountPaid => 'Amount paid';

  @override
  String get rentPaymentDate => 'Payment date';

  @override
  String rentTodayDate(String date) {
    return 'Today, $date';
  }

  @override
  String get rentPaymentMethod => 'Payment method';

  @override
  String get rentReferenceNumber => 'Reference number';

  @override
  String get rentReferenceHint => 'Transfer or cheque number';

  @override
  String get rentGoesToIncome => 'Recorded as income in Money';

  @override
  String get rentGoesToExpense => 'Recorded as an expense in Money';

  @override
  String get rentAddAccountFirst => 'Add an account in Money first';

  @override
  String rentAccountCategory(String account, String category) {
    return 'Account: $account · Category: $category';
  }

  @override
  String get rentConfirmPayment => 'Confirm payment';

  @override
  String get rentEnterValidAmount => 'Enter a valid amount';

  @override
  String rentReportTo(String name) {
    return 'Tell $name you paid';
  }

  @override
  String get rentPaymentProof => 'Proof of payment';

  @override
  String get rentTransferScreenshot => 'Transfer screenshot';

  @override
  String get rentAttachScreenshot => 'Attach a transfer screenshot';

  @override
  String rentReportNote(String name) {
    return 'It is recorded as your expense now and marked “confirmed” once $name approves.';
  }

  @override
  String rentSendTo(String name) {
    return 'Send to $name';
  }

  @override
  String get rentStepReport => 'You report';

  @override
  String rentStepConfirms(String name) {
    return '$name confirms';
  }

  @override
  String get rentStepReceipt => 'You get a receipt';

  @override
  String get rentTakePhoto => 'Take a photo';

  @override
  String get rentFromGallery => 'From gallery';

  @override
  String get rentShareNeedsLogin => 'Sharing needs both sides to be signed in';

  @override
  String rentWhatTheyWillSee(String name) {
    return 'What $name will see';
  }

  @override
  String get rentSeeTermsStatus => 'Amount, due dates and payment status';

  @override
  String get rentEssential => 'Essential';

  @override
  String get rentReceipts => 'Receipts';

  @override
  String get rentNoFileYet => 'No file attached yet';

  @override
  String get rentPrivateNotes => 'Your private notes';

  @override
  String get rentStaysWithYou => 'Stay with you only';

  @override
  String get rentSendInviteVia => 'Send the invite via';

  @override
  String get rentWhatsApp => 'WhatsApp';

  @override
  String get rentMessage => 'Message';

  @override
  String get rentQrCode => 'QR code';

  @override
  String get rentCodeCreatedOnSend => 'The code is created when you send';

  @override
  String get rentCopy => 'Copy';

  @override
  String rentSharePrivacyNote(String name) {
    return '$name won\'t see your accounts or other properties. The code is valid for 7 days, and $name needs to be signed in to Thimmah.';
  }

  @override
  String get rentSendInvite => 'Send invite';

  @override
  String rentInviteMessage(String amount, String code, String property) {
    return 'You are invited to link the rent contract “$property” ($amount per month) in the Thimmah app.\nOpen Thimmah → Money → Rent → “I have an invite code” and enter:\n$code\nThe code is valid for 7 days.';
  }

  @override
  String get rentInviteSubject => 'Invitation to link a rent contract';

  @override
  String get rentScanToLink => 'Scan to link';

  @override
  String rentScanHint(String name) {
    return '$name scans it with their phone camera to open the invite in Thimmah.';
  }

  @override
  String get rentDone => 'Done';

  @override
  String get rentCodeCopied => 'Invite code copied';

  @override
  String get rentReceiptNotFound => 'Receipt not found';

  @override
  String get rentAwaitingLandlordConfirmation =>
      'Waiting for the landlord to confirm';

  @override
  String get rentPaidDone => 'Payment recorded';

  @override
  String rentReceiptFor(String month) {
    return '$month receipt';
  }

  @override
  String rentAddedAsIncome(String category) {
    return 'Added to Money as income · $category';
  }

  @override
  String rentAddedAsExpense(String category) {
    return 'Added to Money as an expense · $category';
  }

  @override
  String get rentReceiptTitle => 'Rent receipt';

  @override
  String get rentBrand => 'Thimmah';

  @override
  String get rentAmountLabel => 'Amount';

  @override
  String get rentSavePdf => 'Save PDF';

  @override
  String get rentShare => 'Share';

  @override
  String get rentRowProperty => 'Property';

  @override
  String get rentRowPeriod => 'Period';

  @override
  String get rentRowMethod => 'Method';

  @override
  String get rentRowReference => 'Reference';

  @override
  String get rentBeforeDue => 'Before rent is due';

  @override
  String get rentRemindMeBefore => 'Remind me';

  @override
  String get rentBefore => '';

  @override
  String rentDaysBeforeWord(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'days before',
      one: 'day before',
    );
    return '$_temp0';
  }

  @override
  String get rentOnDueDay => 'On the due date';

  @override
  String get rentWhenLate => 'When late';

  @override
  String get rentLateSchedule =>
      'A day after the due date, then every 3 days until it is paid.';

  @override
  String get rentBeforeExpiry => 'Before the contract ends';

  @override
  String get rentPreview => 'Preview';

  @override
  String get rentBrandInitial => 'T';

  @override
  String rentReminderPreview(String amount, String property, String when) {
    return 'Rent for $property ($amount) — $when.';
  }

  @override
  String get rentStatsTitle => 'Rent statistics';

  @override
  String get rentIncomeThisYear => 'Rental income this year';

  @override
  String get rentCollected => 'Collected';

  @override
  String get rentMonthlyAverage => 'Monthly average';

  @override
  String get rentCollectionRate => 'Collection rate';

  @override
  String get rentSummary => 'Summary';

  @override
  String get rentIncomeAsLandlord => 'Rental income (as landlord)';

  @override
  String get rentExpenseAsTenant => 'Rent paid (as tenant)';

  @override
  String get rentCurrentlyLate => 'Currently late';

  @override
  String get rentNet => 'Net rent';

  @override
  String get rentInviteNeedsLogin =>
      'Sign in and turn on cloud sync to accept a rent invite.';

  @override
  String get rentEnterInviteCode => 'Enter the invite code';

  @override
  String get rentInviteCodeHint =>
      'Your landlord sends it by message or WhatsApp — 6 letters and numbers.';

  @override
  String get rentViewInvite => 'View invite';

  @override
  String get rentInvitesYou => 'invites you to link a rent contract';

  @override
  String rentPerMonthSuffix(String currency) {
    return '$currency / month';
  }

  @override
  String get rentContractTerm => 'Contract term';

  @override
  String get rentOnAccept => 'When you accept';

  @override
  String rentPromiseExpense(String category) {
    return 'Payments show up as expenses under “$category”.';
  }

  @override
  String rentPromiseReminders(String name) {
    return 'A reminder before each due date, and a receipt for every payment $name confirms.';
  }

  @override
  String rentPromisePrivacy(String name) {
    return '$name can\'t see any of your accounts or expenses.';
  }

  @override
  String rentSentOn(String date) {
    return 'Sent $date';
  }

  @override
  String rentExpires(String when) {
    return 'Expires: $when';
  }

  @override
  String get rentAcceptAndLink => 'Accept and link';

  @override
  String get rentInfoWrong => 'The details are wrong';

  @override
  String get rentEnterFullCode => 'Enter the full invite code';

  @override
  String get rentInvalidCode => 'The code is wrong or has expired';

  @override
  String get rentWhatToCorrect => 'What needs correcting?';

  @override
  String get rentCorrectionHint => 'e.g. The rent is 240, not 250';

  @override
  String get rentSendToLandlord => 'Send to landlord';

  @override
  String get rentReturnedForCorrection =>
      'Sent back to the landlord to correct';

  @override
  String rentTag(String month) {
    return 'Rent · $month';
  }

  @override
  String get rentNotLinked => 'This contract is not linked';

  @override
  String rentWithName(String name, String property) {
    return '$property · with $name';
  }

  @override
  String get rentNewRequest => 'New request';

  @override
  String rentOpenCount(String n) {
    return 'Open · $n';
  }

  @override
  String get rentClosed => 'Closed';

  @override
  String get rentNoOpenRequests => 'No open requests';

  @override
  String get rentNoClosedRequests => 'No closed requests';

  @override
  String get rentFromYou => 'From you';

  @override
  String rentFromName(String name) {
    return 'From $name';
  }

  @override
  String rentPostponeTitle(String month) {
    return 'Postpone the $month payment';
  }

  @override
  String rentPlusDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '+$count days',
      one: '+1 day',
    );
    return '$_temp0';
  }

  @override
  String get rentAccept => 'Accept';

  @override
  String get rentDecline => 'Decline';

  @override
  String get rentPostponeAcceptNote =>
      'Accepting moves the due date and reminders automatically.';

  @override
  String rentRenewalLine(String amount) {
    return 'Renewal · $amount';
  }

  @override
  String rentDepositLine(String amount) {
    return 'Deposit settlement · $amount deducted';
  }

  @override
  String get rentMaintenanceRequest => 'Maintenance request';

  @override
  String get rentRequest => 'Request';

  @override
  String get rentKindMaintenance => 'Maintenance';

  @override
  String get rentKindRenewalWish => 'Renewal request';

  @override
  String get rentKindOther => 'Other';

  @override
  String get rentKindPostpone => 'Postpone a payment';

  @override
  String get rentKindRenewal => 'Contract renewal';

  @override
  String get rentStepSent => 'Sent';

  @override
  String get rentStepInProgress => 'In progress';

  @override
  String get rentSendRenewalOffer => 'Send a renewal offer';

  @override
  String get rentAwaitingYourReply => 'Awaiting your reply';

  @override
  String get rentAwaitingReply => 'Awaiting reply';

  @override
  String get rentCounterOffer => 'Counter-offer';

  @override
  String get rentObjection => 'Objection';

  @override
  String get rentAccepted => 'Accepted';

  @override
  String get rentDeclined => 'Declined';

  @override
  String get rentShortReplyOptional => 'Short reply (optional)';

  @override
  String get rentDeclineReason => 'Reason for declining';

  @override
  String get rentReplyHint => 'e.g. The technician is coming on Saturday at 10';

  @override
  String get rentSend => 'Send';

  @override
  String rentToName(String name, String property) {
    return 'To $name · $property';
  }

  @override
  String get rentNothingToPostpone =>
      'There are no unpaid payments to postpone.';

  @override
  String get rentPaymentField => 'Payment';

  @override
  String get rentNewDate => 'New date';

  @override
  String get rentPickDate => 'Pick a date';

  @override
  String get rentReason => 'Reason';

  @override
  String get rentDescription => 'Description';

  @override
  String get rentHintMaintenance =>
      'e.g. Water has been leaking under the kitchen sink for two days.';

  @override
  String get rentHintPostpone => 'e.g. My salary is late this month.';

  @override
  String get rentHintRenewal => 'e.g. I would like to renew for another year.';

  @override
  String get rentHintOther => 'Write your request';

  @override
  String get rentPhotos => 'Photos';

  @override
  String get rentPriority => 'Priority';

  @override
  String get rentUrgent => 'Urgent';

  @override
  String get rentNormal => 'Normal';

  @override
  String get rentSendRequest => 'Send request';

  @override
  String get rentDescribeRequest => 'Describe your request';

  @override
  String get rentPickPaymentAndDate => 'Choose the payment and the new date';

  @override
  String get rentToday => 'Today';

  @override
  String get rentYesterday => 'Yesterday';

  @override
  String get rentOfferNotFound => 'Offer not found';

  @override
  String get rentYourRenewalOffer => 'Your renewal offer';

  @override
  String rentRenewTitle(String property) {
    return 'Renew $property';
  }

  @override
  String get rentCurrent => 'Current';

  @override
  String get rentProposed => 'Proposed';

  @override
  String get rentRentRow => 'Rent';

  @override
  String get rentStarts => 'Starts';

  @override
  String get rentYearlyDifference => 'Difference over a year';

  @override
  String rentYouProposedCounter(String amount, String name) {
    return 'You proposed $amount — waiting for $name';
  }

  @override
  String rentTenantProposes(String amount) {
    return 'The tenant proposes $amount';
  }

  @override
  String rentReplyBy(String date) {
    return 'Please reply by $date';
  }

  @override
  String get rentRenewalAcceptedNote =>
      'Renewal accepted — the new payments were created for both sides.';

  @override
  String get rentOfferClosed => 'This offer is closed.';

  @override
  String get rentAcceptRenewal => 'Accept renewal';

  @override
  String get rentProposeOtherAmount => 'Propose another amount';

  @override
  String rentAcceptCreatesPayments(String payments) {
    return 'Accepting creates $payments for both sides automatically.';
  }

  @override
  String rentAdoptAndResend(String amount) {
    return 'Accept $amount and resend';
  }

  @override
  String get rentWithdrawOffer => 'Withdraw offer';

  @override
  String get rentWithdrawnReply => 'The landlord withdrew the offer';

  @override
  String rentRenewalIntro(String end, String start) {
    return 'The current contract ends $end. The renewal starts $start.';
  }

  @override
  String get rentProposedMonthly => 'Proposed monthly rent';

  @override
  String get rentReplyDeadline => 'Reply deadline';

  @override
  String get rentMessageToTenant => 'Message to the tenant';

  @override
  String get rentRenewalNoteHint =>
      'e.g. A small increase due to higher service fees.';

  @override
  String get rentSendOffer => 'Send offer';

  @override
  String get rentEnterProposedRent => 'Enter the proposed rent';

  @override
  String rentOfferSentReply(String amount) {
    return 'A renewal offer of $amount was sent';
  }

  @override
  String get rentReplacedReply => 'Replaced by a revised offer';

  @override
  String get rentShortMessageOptional => 'Short message (optional)';

  @override
  String get rentContractEnded => 'Contract ended';

  @override
  String get rentRefundToYou => 'Returned to you';

  @override
  String get rentRefundToTenant => 'Returned to the tenant';

  @override
  String rentOutOfDeposit(String amount) {
    return 'Out of a $amount deposit';
  }

  @override
  String get rentDeductions => 'Deductions';

  @override
  String get rentNoDeductions =>
      'No deductions — the full deposit is returned.';

  @override
  String get rentDeductionsTotal => 'Total deductions';

  @override
  String get rentAddDeduction => 'Add deduction';

  @override
  String rentDeductionsAddedBy(String date, String name) {
    return '$name added the deductions · $date';
  }

  @override
  String rentObjectionTo(String item) {
    return 'Objection to “$item”';
  }

  @override
  String get rentSettlementDone =>
      'Settled — the contract is closed for both sides.';

  @override
  String get rentSettlementTenantNote =>
      'Once you approve, the amount is recorded as your income and the contract closes for both sides.';

  @override
  String get rentSettlementLandlordNote =>
      'Each deduction needs evidence or a contract clause. Once the tenant approves, the contract closes for both sides.';

  @override
  String get rentSendSettlement => 'Send settlement to the tenant';

  @override
  String rentApproveAndReceive(String amount) {
    return 'Approve and receive $amount';
  }

  @override
  String get rentObjectToItem => 'Object to an item';

  @override
  String get rentDropAndResend => 'Remove the item and resend';

  @override
  String get rentDepositDeduction => 'Deposit deduction';

  @override
  String get rentItem => 'Item';

  @override
  String get rentItemHint => 'e.g. Door handle repair';

  @override
  String get rentEvidence => 'Evidence';

  @override
  String get rentEvidenceHint =>
      'Technician\'s invoice / clause 7 of the contract';

  @override
  String get rentAddAction => 'Add';

  @override
  String get rentEnterItemAndAmount => 'Enter the item and amount';

  @override
  String get rentDeductionNeedsEvidence =>
      'Each deduction needs evidence or a contract clause';

  @override
  String get rentSendObjection => 'Send objection';

  @override
  String get rentReplacedSettlementReply => 'Replaced by a revised settlement';

  @override
  String get rentRoleLandlord => 'Landlord';

  @override
  String rentLinkedSince(String date) {
    return 'Linked since $date';
  }

  @override
  String get rentActive => 'Active';

  @override
  String get rentStopped => 'Stopped';

  @override
  String rentTheySee(String name) {
    return '$name sees';
  }

  @override
  String get rentTheyDontSee => 'Doesn\'t see';

  @override
  String get rentSeesPayments => 'Payments and their status';

  @override
  String get rentSeesReceiptsFile => 'Receipts and the contract file';

  @override
  String get rentSeesRequestsActivity => 'Requests and activity';

  @override
  String get rentSeesReports => 'Payment reports and proofs';

  @override
  String get rentSeesYourRequests => 'Your requests';

  @override
  String get rentSeesYourResponses => 'Your approvals or objections';

  @override
  String get rentHiddenAccounts => 'Your accounts and balance';

  @override
  String get rentHiddenProperties => 'Your other properties';

  @override
  String get rentHiddenExpenses => 'Your other expenses';

  @override
  String get rentHiddenContracts => 'Your other contracts';

  @override
  String get rentPermissions => 'Permissions';

  @override
  String get rentCanReportPayments => 'Can report a payment';

  @override
  String get rentCanSendRequests => 'Can send requests';

  @override
  String get rentAutoSendReceipt =>
      'Send the receipt automatically after confirming';

  @override
  String get rentStopSharing => 'Stop sharing';

  @override
  String get rentUnlink => 'Unlink';

  @override
  String rentStopSharingNote(String name) {
    return 'The contract stays with you as it is, and $name keeps their receipts.';
  }

  @override
  String get rentUnlinkNote =>
      'Your copy of the contract and receipts stays with you.';

  @override
  String get rentStopSharingTitle => 'Stop sharing?';

  @override
  String rentStopSharingBody(String name) {
    return '$name won\'t see any new updates to this contract. No past records are deleted.';
  }

  @override
  String get rentStop => 'Stop';

  @override
  String get spaceKindTrip => 'Trip';

  @override
  String get spaceKindFlat => 'Shared flat';

  @override
  String get spaceKindFamily => 'Family';

  @override
  String get spaceKindFriends => 'Friends';

  @override
  String get spaceKindProject => 'Project';

  @override
  String get spaceKindOther => 'Other';

  @override
  String get spaceCategoryFood => 'Restaurants';

  @override
  String get spaceCategoryStay => 'Stay';

  @override
  String get spaceCategoryTransport => 'Transport';

  @override
  String get spaceCategoryActivities => 'Activities';

  @override
  String get spaceCategoryGroceries => 'Groceries';

  @override
  String get spaceCategoryUtilities => 'Utilities';

  @override
  String get spaceCategoryOther => 'Other';

  @override
  String get spaceNotFound => 'Space not found';

  @override
  String get spaceExpenseNotFound => 'Expense not found';

  @override
  String get spaceArchivedTitle => 'Archived spaces';

  @override
  String get spaceNoArchived => 'No archived spaces';

  @override
  String spaceMembersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String get spaceWhoPaid => 'Who paid';

  @override
  String get spaceShares => 'Shares';

  @override
  String get spaceGiftNoDebtNote => 'A gift payment — no debt on anyone.';

  @override
  String get spaceDeleteExpenseTitle => 'Delete this expense?';

  @override
  String get spaceDeleteExpenseBody =>
      'Its Money transaction will be deleted too, if one was recorded.';

  @override
  String get spaceEditTitle => 'Edit space';

  @override
  String get spaceName => 'Name';

  @override
  String get spaceDate => 'Date';

  @override
  String get spaceBudget => 'Budget';

  @override
  String get spaceSaveShort => 'Save';

  @override
  String get spaceFromReceipt => 'From receipt';

  @override
  String get spaceExpenseName => 'Expense name';

  @override
  String get spacePaid => 'Paid';

  @override
  String spacePeopleCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people',
      one: '1 person',
    );
    return '$_temp0';
  }

  @override
  String get spaceMoreThanOnePerson => 'More than one person';

  @override
  String get spaceGiftPaymentNoDebt => 'Gift payment — no debt';

  @override
  String get spaceSplitMethod => 'Split method';

  @override
  String get spaceSplitEqual => 'Equally';

  @override
  String get spaceSplitExact => 'Amounts';

  @override
  String get spaceSplitShares => 'Shares';

  @override
  String get spaceSplitForEveryone => 'For everyone';

  @override
  String spaceSharesExceedTotal(String amount) {
    return 'Shares exceed the total by $amount';
  }

  @override
  String spaceRemainingUnassigned(String amount) {
    return '$amount still unassigned';
  }

  @override
  String get spaceGuestSuffix => 'guest';

  @override
  String get spaceEnterAmountHint =>
      'Enter the amount to see the effect on Money and balances.';

  @override
  String spaceWillRecordGift(String amount) {
    return '$amount will be recorded as a gift expense with no debt on anyone.';
  }

  @override
  String spaceWillRecordDebtOnly(String amount) {
    return '$amount will be recorded as a debt on you in the space, with no transaction in your account.';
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
      other: 'people',
      one: 'person',
    );
    return '$paid will be recorded as an expense in your account, and $credit owed to you by $count $_temp0.';
  }

  @override
  String get spaceExpenses => 'Expenses';

  @override
  String get spaceExpenseSingular => 'Expense';

  @override
  String get spaceYourTurnTitle => 'Your turn for household shopping';

  @override
  String get spaceRecurringBills => 'Recurring bills';

  @override
  String get spaceAdd => 'Add';

  @override
  String get spaceNoRecurringBillsYet =>
      'No recurring bills yet — internet, electricity, rent...';

  @override
  String get spaceThisMonth => 'This month';

  @override
  String get spaceWhoPaidWhatNote =>
      'What each person paid toward shared expenses';

  @override
  String spaceFairnessTurnNote(String most, String least) {
    return '$most paid the last two times · $least contributed least';
  }

  @override
  String spacePayerSuffix(String name) {
    return '$name pays';
  }

  @override
  String get spaceLinkedToRentContract => 'Linked to a rent contract';

  @override
  String get spaceVariableAmount => 'Variable amount';

  @override
  String spaceFixedMonthlyAmount(String amount, String payer) {
    return '$amount · monthly$payer';
  }

  @override
  String spaceDueDayOfMonth(String day) {
    return 'Day $day of the month';
  }

  @override
  String get spaceDeleteRecurringBillTitle => 'Delete this recurring bill?';

  @override
  String get spaceRecurringBillTitle => 'Recurring bill';

  @override
  String get spaceBillNameHint => 'Internet, electricity, rent...';

  @override
  String get spaceAmount => 'Amount';

  @override
  String get spaceFixed => 'Fixed';

  @override
  String get spaceVariable => 'Variable';

  @override
  String get spaceDueDate => 'Due day';

  @override
  String get spaceWhoPays => 'Who pays';

  @override
  String get spaceLinkToRentContract => 'Link to a rent contract';

  @override
  String get spaceNoLink => 'No link';

  @override
  String get spaceNextInviteMembers => 'Next: invite members';

  @override
  String spaceCreateWithMembersCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return 'Create space · $_temp0';
  }

  @override
  String get spaceNewSpace => 'New space';

  @override
  String get spaceNameHintTrip => 'e.g. Aqaba trip';

  @override
  String get spaceNameHintFlat => 'e.g. Jubeiha flat';

  @override
  String get spaceNameHintFamily => 'e.g. Household budget';

  @override
  String get spaceNameHintGeneric => 'Space name';

  @override
  String get spaceWorkMethod => 'How it works';

  @override
  String get spaceModeSplitTitle => 'Everyone pays, then we settle';

  @override
  String get spaceModeSplitBody =>
      'Whoever pays is recorded, and a balance tracks who\'s owed and who owes.';

  @override
  String get spaceModePotTitle => 'Shared pot';

  @override
  String get spaceModePotBody =>
      'Everyone contributes to one balance, and expenses are drawn from it.';

  @override
  String get spaceWhoIsWithYou => 'Who\'s with you?';

  @override
  String get spaceAdminTag => 'Admin';

  @override
  String get spaceGuest => 'Guest';

  @override
  String get spaceFromYourContacts => 'From your contacts';

  @override
  String get spaceNoPeopleYet => 'No one in your People list yet';

  @override
  String get spaceGuestInfoNote =>
      'A guest is included in the split right away. They\'ll get a link, and once they sign up their share moves to their own account.';

  @override
  String get spaceGuestNameTitle => 'Guest name';

  @override
  String get spaceGuestNameHint => 'e.g. Dana';

  @override
  String get spaceEnterName => 'Type the space\'s name';

  @override
  String get spaceYourBalanceInSpace => 'Your balance in the space';

  @override
  String get spaceOwedToYouShort => 'owed to you';

  @override
  String get spaceOwedByYouShort => 'you owe';

  @override
  String spaceYouPaidAmount(String amount) {
    return 'You paid $amount';
  }

  @override
  String spaceYourShareAmount(String amount) {
    return 'Your share $amount';
  }

  @override
  String get spaceSettleUp => 'Settle up';

  @override
  String get spaceRemindEveryone => 'Remind everyone';

  @override
  String get spaceBalances => 'Balances';

  @override
  String get spaceActivity => 'Activity';

  @override
  String spaceDayNumber(num day) {
    return 'Day $day';
  }

  @override
  String get spaceNoExpensesYet => 'No expenses yet';

  @override
  String spaceGiftPayerLine(String name) {
    return '$name paid for everyone · gift';
  }

  @override
  String get spaceYouPaidVerb => 'You paid';

  @override
  String spacePersonPaidVerb(String name) {
    return '$name paid';
  }

  @override
  String spacePayersCountLine(num count, String amount) {
    return '$count payers · $amount';
  }

  @override
  String get spaceNothing => 'Nothing';

  @override
  String get spaceEven => 'Even';

  @override
  String spaceActivityAdded(String actor, String title) {
    return '$actor added “$title”';
  }

  @override
  String spaceActivityConfirmedReceipt(String to, String from) {
    return '$to confirmed receiving from $from';
  }

  @override
  String get spaceNoActivityYet => 'No activity yet.';

  @override
  String get spaceReminderSentToAll =>
      'A reminder was sent to everyone who owes';

  @override
  String get spaceSignInToAcceptInvite =>
      'Sign in and enable cloud sync to accept a space invite.';

  @override
  String get spaceInviteCodeHint =>
      'The code comes from one of the members — 6 letters and numbers.';

  @override
  String get spacePreviewInvite => 'Preview invite';

  @override
  String get spaceOneOfTheMembers => 'one of the members';

  @override
  String get spaceInvitesYou => 'invites you';

  @override
  String get spaceInvitePrivacyNote =>
      'Your expenses in this space go into your own accounts. No one sees your accounts or your other spaces.';

  @override
  String get spaceAcceptAndJoin => 'Accept and join';

  @override
  String spaceWhoPaidTitle(String amount, String currency) {
    return 'Who paid? · $amount $currency';
  }

  @override
  String spaceSumOfTotal(String sum, String total) {
    return '$sum of $total';
  }

  @override
  String spaceRemainingAmount(String amount) {
    return '$amount left';
  }

  @override
  String spaceExcessAmount(String amount) {
    return '$amount extra';
  }

  @override
  String spaceDistributeRemainingFirst(String amount) {
    return 'Distribute the remaining $amount first';
  }

  @override
  String get spaceDone => 'Done';

  @override
  String spacePotSubtitle(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return 'Shared pot · $_temp0';
  }

  @override
  String get spaceSettings => 'Settings';

  @override
  String get spaceInThePot => 'In the pot';

  @override
  String spaceSpentOfBudgetThisMonth(String spent, String budget) {
    return '$spent of $budget spent this month';
  }

  @override
  String spaceRunwayDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'lasts about $days days',
      one: 'lasts about 1 day',
    );
    return '$_temp0';
  }

  @override
  String get spaceDeposit => 'Deposit';

  @override
  String get spaceWithdrawal => 'Withdrawal';

  @override
  String get spaceMonthContributions => 'This month\'s contributions';

  @override
  String get spaceLastSpent => 'Last spent';

  @override
  String get spaceNoPotSpendingYet => 'No pot spending yet.';

  @override
  String get spacePersonalExpenseSuffix => 'personal expense';

  @override
  String spaceReminderSentTo(String name) {
    return 'A reminder was sent to $name';
  }

  @override
  String get spaceRemindShort => 'Remind';

  @override
  String get spaceDepositToPot => 'Deposit to the pot';

  @override
  String get spaceWithdrawalFromPot => 'Withdrawal from the pot';

  @override
  String get spaceWhoContributed => 'Who contributed';

  @override
  String get spaceNote => 'Note';

  @override
  String get spaceMonthContributionHint => 'This month\'s contribution';

  @override
  String get spacePotSpendingHint => 'Carrefour, water bill...';

  @override
  String get spaceSplitByReceipt => 'Split by receipt';

  @override
  String get spaceTapNamesUnderItem => 'Tap the names under each item';

  @override
  String get spaceAddItem => 'Add item';

  @override
  String get spaceTaxAndServicePrefix => '+ tax and service';

  @override
  String get spaceConfirmSplit => 'Confirm split';

  @override
  String get spacePhotographReceiptHint =>
      'Photograph the receipt or pick it from your gallery';

  @override
  String get spaceOnDeviceOcrNote =>
      'Items are read automatically on your device — the photo never leaves it.';

  @override
  String get spaceCamera => 'Camera';

  @override
  String get spaceGallery => 'Gallery';

  @override
  String get spaceEnterItemsManually => 'Enter items manually';

  @override
  String get spaceNoItemsRead => 'No items read';

  @override
  String spaceItemsReadAutomatically(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items read automatically',
      one: '1 item read automatically',
    );
    return '$_temp0';
  }

  @override
  String get spaceEveryoneTag => 'Everyone';

  @override
  String get spaceReceiptReadFailed =>
      'Couldn\'t read the receipt — enter the items manually';

  @override
  String get spaceNewItem => 'New item';

  @override
  String get spaceReceiptDefaultTitle => 'Receipt';

  @override
  String get spaceSettingsTitle => 'Space settings';

  @override
  String spaceMembersCountHeading(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return 'Members · $_temp0';
  }

  @override
  String get spaceAddMember => 'Add member';

  @override
  String get spaceSharingAndInvite => 'Sharing and invite';

  @override
  String get spaceShareWithOthers => 'Share with others';

  @override
  String get spaceLeaveSpace => 'Leave space';

  @override
  String get spaceDeleteSpace => 'Delete space';

  @override
  String get spaceGuestNoAccount => 'Guest without an account';

  @override
  String spaceRemoveMemberTitle(String name) {
    return 'Remove $name?';
  }

  @override
  String get spaceRemove => 'Remove';

  @override
  String spaceInviteShareMessage(String name, String code) {
    return 'I\'m inviting you to the space “$name” on Thimmah. Open Thimmah ← Money ← Spaces ← “I have an invite code” and enter:\n$code';
  }

  @override
  String get spaceLeaveSpaceQuestion => 'Leave the space?';

  @override
  String get spaceDeleteSpaceQuestion => 'Delete the space?';

  @override
  String get spaceLeaveSpaceNote =>
      'Your record of it stays as is, and the others keep their copy.';

  @override
  String get spaceDeleteSpaceNote =>
      'The expenses recorded in Money stay as they are.';

  @override
  String get spaceLeaveShort => 'Leave';

  @override
  String spaceSettleTitle(String name) {
    return 'Settle $name';
  }

  @override
  String spaceExpensesCountSubtitle(String name, num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$name · $_temp0';
  }

  @override
  String get spaceAllSettledNote =>
      'All balances are even — no transfers needed.';

  @override
  String spaceTransfersInsteadOf(num count, num theoretical) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count transfers',
      one: '1 transfer',
    );
    return 'Only $_temp0 instead of $theoretical';
  }

  @override
  String get spaceSimplifiedDebtsNote =>
      'We simplified the balances between members';

  @override
  String spaceRecordReceivedFrom(String name) {
    return 'Record what you received from $name';
  }

  @override
  String get spaceSettlementRecordsIncomeNote =>
      'Settling records income in your account and closes the balance for both sides.';

  @override
  String get spaceMethodTransfer => 'Transfer';

  @override
  String get spaceMethodPartial => 'Partial';

  @override
  String get spaceFullAmount => 'Full amount';

  @override
  String get spaceReceivedConfirm => 'Confirm received';

  @override
  String get spaceEnterValidAmount => 'Enter a valid amount';

  @override
  String get spaceSharingRequiresSignIn => 'Sharing requires signing in';

  @override
  String spaceShareSpaceTitle(String name) {
    return 'Share “$name”';
  }

  @override
  String spaceLocalMembersWillMove(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count local members will move',
      one: '1 local member will move',
    );
    return '$_temp0 to the shared space';
  }

  @override
  String get spaceLocalMembersGuestNote =>
      'Local members (without a real account) stay as guests — the real members can invite them later with the same space code.';

  @override
  String get spaceCodeCreatedOnSend => 'The code is created when you send';

  @override
  String get spaceCopy => 'Copy';

  @override
  String get spaceSendInvite => 'Send invite';

  @override
  String get spaceInviteCodeCopied => 'Invite code copied';

  @override
  String spaceStatisticsTitle(String name) {
    return '$name statistics';
  }

  @override
  String get spaceTotalExpenses => 'Total expenses';

  @override
  String spacePerPersonAmount(String amount) {
    return 'About $amount per person';
  }

  @override
  String spaceExpensesCountShort(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count expenses',
      one: '1 expense',
    );
    return '$_temp0';
  }

  @override
  String get spaceByCategory => 'By category';

  @override
  String get spaceByMember => 'By member';

  @override
  String get spaceShare => 'Share';

  @override
  String get spaceTripEnded => 'The trip ended';

  @override
  String spaceDaysCount(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get spaceSummaryTitle => 'Space summary';

  @override
  String spaceCostTotal(String name, String amount, String currency) {
    return '$name cost $amount $currency';
  }

  @override
  String spaceUnderBudgetBy(String amount) {
    return '$amount under budget';
  }

  @override
  String spaceOverBudgetBy(String amount) {
    return '$amount over budget';
  }

  @override
  String get spaceTopPayer => 'Top payer';

  @override
  String get spaceMostExpensiveDay => 'Most expensive day';

  @override
  String get spaceAllSettledAmongEveryone => 'Everyone is settled up';

  @override
  String get spaceStillUnsettled => 'There are still unsettled balances';

  @override
  String get spaceUnarchive => 'Unarchive';

  @override
  String get spaceArchiveSpace => 'Archive space';

  @override
  String get spaceShareSummaryAsPdf => 'Share summary as PDF';

  @override
  String get spaceStatistics => 'Statistics';

  @override
  String get spacesTitle => 'Spaces';

  @override
  String get spaceHaveInviteCode => 'I have an invite code';

  @override
  String get spaceStartFirstSpace => 'Start your first shared space';

  @override
  String get spaceEmptyStateBody =>
      'A trip, a shared flat, or a family — every expense is split the moment it\'s added, and settling up takes the fewest transfers.';

  @override
  String get spaceHaveInviteCodeQuestion => 'Have an invite code?';

  @override
  String get spaceOwedToYouAcrossSpaces => 'Owed to you across all spaces';

  @override
  String spaceArchivedCount(num count) {
    return 'Archived spaces · $count';
  }

  @override
  String get spaceNoActivityShort => 'No activity yet';

  @override
  String spaceLastActivity(String date) {
    return 'Last activity $date';
  }

  @override
  String spaceSpentOfBudget(String spent, String budget, String currency) {
    return '$spent of $budget $currency budget';
  }

  @override
  String get spaceEndsToday => 'Ends today';

  @override
  String spaceDaysLeft(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: '1 day left',
    );
    return '$_temp0';
  }

  @override
  String get debtsAndPeopleShortcut => 'Debts & people';

  @override
  String get sharedSpacesShortcut => 'Shared spaces';

  @override
  String get searchByNoteOrPerson => 'Search by note or person';

  @override
  String get personShort => 'Person';

  @override
  String get needsFollowUp => 'Needs follow-up';

  @override
  String get theRest => 'The rest';

  @override
  String get owedToMeTotal => 'Owed to you';

  @override
  String get owedByMeTotal => 'You owe others';

  @override
  String netInYourFavor(String amount) {
    return 'Net $amount in your favor';
  }

  @override
  String netAgainstYou(String amount) {
    return 'Net $amount against you';
  }

  @override
  String get recordFirstDebt => 'Record your first debt';

  @override
  String get recordFirstDebtHint =>
      'Add a person you gave or took money from, and Thimmah keeps the account and reminds both sides.';

  @override
  String get addPersonAction => 'Add person';

  @override
  String get chooseFromContacts => 'Choose from contacts';

  @override
  String get orStartWith => 'Or start with';

  @override
  String get iGaveSomeoneMoney => 'I gave someone money';

  @override
  String get iTookMoneyFromSomeone => 'I took money from someone';

  @override
  String get sharedExpenseWithGroup => 'Shared expense with a group';

  @override
  String get contactPickFailed => 'Couldn\'t pick the contact';

  @override
  String get owedToMeShort => 'owed to you';

  @override
  String get owedByMeShort => 'you owe';

  @override
  String overdueByDays(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Overdue $days days',
      one: 'Overdue 1 day',
    );
    return '$_temp0';
  }

  @override
  String get dueTodayLabel => 'Due today';

  @override
  String dueInDaysLabel(num days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Due in $days days',
      one: 'Due in 1 day',
    );
    return '$_temp0';
  }

  @override
  String get billShort => 'Bill';

  @override
  String get overdueSection => 'Overdue';

  @override
  String get thisWeekSection => 'This week';

  @override
  String get laterSection => 'Later';

  @override
  String get dueWithin7Days => 'Due within 7 days';

  @override
  String billsCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bills',
      one: '1 bill',
    );
    return '$_temp0';
  }

  @override
  String overdueCountLabel(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count overdue',
      one: '1 overdue',
    );
    return '$_temp0';
  }

  @override
  String wasDueOn(String date) {
    return 'Was due $date';
  }

  @override
  String get electricityBill => 'Electricity';

  @override
  String get waterBill => 'Water';

  @override
  String get internetBill => 'Internet';

  @override
  String get mobileBill => 'Mobile';

  @override
  String get gasBill => 'Gas';

  @override
  String get schoolInstallmentBill => 'School installment';

  @override
  String get noBillsYet => 'No bills yet';

  @override
  String get noBillsYetHint =>
      'Add your monthly bills, and Thimmah reminds you before they\'re due and logs them as expenses once paid.';

  @override
  String get startWithOneOfThese => 'Start with one of these';

  @override
  String get scanBill => 'Scan bill';

  @override
  String get createAccountAction => 'Create account';

  @override
  String get accountTypeSetting => 'Account type';

  @override
  String get accountTypeBusinessHint => 'Switching doesn\'t delete any data';

  @override
  String get accountTypePersonalHint => 'Switching doesn\'t delete any data';

  @override
  String get accountTypeBusiness => 'Business';

  @override
  String get accountTypePersonal => 'Personal';

  @override
  String get privateModeSetting => 'Private mode';

  @override
  String get privateModeHint => 'Hide amounts on all screens';

  @override
  String get appLockSetting => 'App lock';

  @override
  String get appLockOnHint => 'Face ID or fingerprint';

  @override
  String get autoLockSetting => 'Auto-lock';

  @override
  String get autoLockAfterMinute => 'After 1 minute';

  @override
  String get sectionNotifications => 'Notifications';

  @override
  String get remindersSetting => 'Reminders';

  @override
  String get enabledLabel => 'Enabled';

  @override
  String get sectionPreferences => 'Preferences';

  @override
  String get defaultCurrencySetting => 'Default currency';

  @override
  String get defaultCurrencyHint => 'The currency used across all screens';

  @override
  String get backupAndRestoreSetting => 'Backup & restore';

  @override
  String get editHistorySetting => 'Edit history';

  @override
  String get sectionSupport => 'Support';

  @override
  String get helpAndSupportSetting => 'Help & support';

  @override
  String get privacyAndTermsSetting => 'Privacy & terms';

  @override
  String aboutVersionLine(String version) {
    return 'Thimmah · Version $version';
  }

  @override
  String get couldNotOpenLink => 'Couldn\'t open the link';

  @override
  String get letsStart => 'Let\'s start';

  @override
  String get welcomeToApp => 'Welcome to Thimmah';

  @override
  String get needsYourAttention => 'Needs your attention';

  @override
  String allCountLabel(num count) {
    return 'All · $count';
  }

  @override
  String get viewAllAction => 'View all';

  @override
  String get remindAction => 'Remind him';

  @override
  String get viewAction => 'View';

  @override
  String get expenseAction => 'Expense';

  @override
  String get incomeAction => 'Income';

  @override
  String get newDebtAction => 'New debt';

  @override
  String get scanAction => 'Scan';

  @override
  String get setUpYourThimmah => 'Set up your Thimmah';

  @override
  String stepOfThree(num step) {
    return '$step of 3';
  }

  @override
  String get addCurrentBalance => 'Add your current balance';

  @override
  String get addCurrentBalanceHint => 'Cash or bank account';

  @override
  String get recordFirstDebtStep => 'Record your first debt';

  @override
  String get recordFirstDebtStepHint => 'Who owes you or who you owe';

  @override
  String get addBillOrRentStep => 'Add a bill or rent';

  @override
  String get addBillOrRentStepHint =>
      'And Thimmah reminds you before the due date';

  @override
  String get startAction => 'Start';

  @override
  String get autoLockImmediate => 'Immediately';

  @override
  String get autoLockOneMinute => 'After 1 minute';

  @override
  String get autoLockFiveMinutes => 'After 5 minutes';

  @override
  String get autoLockFifteenMinutes => 'After 15 minutes';

  @override
  String get orSeparator => 'or';

  @override
  String get pcPasteTooltip => 'Paste a message';

  @override
  String get pcEmptyTitle => 'No new transactions';

  @override
  String get pcEmptyBody =>
      'When a payment message arrives from your bank, it will show up here for you to confirm.';

  @override
  String pcPendingCount(Object count) {
    return 'Waiting for confirmation ($count)';
  }

  @override
  String get pcPasteTitle => 'Paste a bank message';

  @override
  String get pcPasteHint => 'Your card was debited JOD 25.500 at …';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get pcAnalyze => 'Analyze';

  @override
  String get pcNoPaymentFound =>
      'We couldn\'t find a clear payment in this message';

  @override
  String get pcAlreadyAdded => 'This message was already added';

  @override
  String get pcAddAccountFirst => 'Add an account first from the Money screen';

  @override
  String get pcStatusGranted => 'Automatic capture is on';

  @override
  String get pcStatusNotGranted => 'Automatic capture is off';

  @override
  String get pcStatusShortcuts => 'Capture via Shortcuts';

  @override
  String get pcStatusUnsupported => 'Automatic capture isn\'t available here';

  @override
  String get pcPrivacy =>
      'Messages are read on your device only and never uploaded to any server.';

  @override
  String get pcGrantedBody =>
      'Every bank payment message that reaches your phone will show up here, with a notification to confirm it.';

  @override
  String get pcNotGrantedBody =>
      'Allow Thimmah to read your messaging app notifications so bank messages are captured as soon as they arrive. Only messages with an amount and payment words are read; nothing else is stored.';

  @override
  String get pcEnableInSettings => 'Enable in Settings';

  @override
  String get pcShortcutsCollapsed =>
      'A Shortcuts automation sends your bank messages to Thimmah automatically.';

  @override
  String get pcShortcutsIntro =>
      'iPhone doesn\'t let apps read messages, but the Shortcuts app can send them to Thimmah automatically (one-time setup):';

  @override
  String get pcShortcutsStep1 =>
      'Open the Shortcuts app → Automation → New Automation.';

  @override
  String get pcShortcutsStep2 =>
      'Choose \"Message\", and under \"Message Contains\" type a word your bank always uses (e.g. \"debited\" or \"purchase\"), or pick the sender.';

  @override
  String get pcShortcutsStep3 => 'Choose \"Run Immediately\".';

  @override
  String get pcShortcutsStep4 =>
      'Add the Thimmah action \"Record payment message\" and set \"Message\" to \"Shortcut Input\".';

  @override
  String get pcShortcutsFooter =>
      'Repeat for each word or bank you want. Running without confirmation needs iOS 17 or later.';

  @override
  String get pcUnsupportedBody =>
      'Automatic capture works on Android and iPhone (iOS 16+). You can paste a bank message manually with the button above.';

  @override
  String pcMatchesBill(Object name) {
    return 'Matches bill: $name';
  }

  @override
  String get pcDismiss => 'Dismiss';

  @override
  String get pcRecord => 'Record';

  @override
  String get pcConfirmTitle => 'Confirm transaction';

  @override
  String get pcAmount => 'Amount';

  @override
  String get pcDescription => 'Description';

  @override
  String get commonAccount => 'Account';

  @override
  String get commonCategory => 'Category';

  @override
  String get pcPayBillOptional => 'Pays a bill (optional)';

  @override
  String get pcNoBill => 'No bill';

  @override
  String get pcBillWillBePaid => 'The bill will be marked as paid.';

  @override
  String get pcRecordInMoney => 'Record in Money';

  @override
  String get pcInvalidAmount => 'Enter a valid amount greater than zero';

  @override
  String get pcRecordedBillPaid => 'Recorded and the bill was marked as paid';

  @override
  String get pcRecorded => 'Transaction recorded';

  @override
  String pcBillNote(Object name) {
    return 'Bill: $name';
  }

  @override
  String get scJoinByCode => 'Join with code';

  @override
  String get scNewCircle => 'New circle';

  @override
  String get scFinishedCircles => 'Finished circles';

  @override
  String get scEmptyTitle => 'Organize your savings circle';

  @override
  String get scEmptyBody =>
      'Add the members and payout order, and track who paid each round. We\'ll remind you of your payment dates and payout day, and everything shows on the calendar.';

  @override
  String get scCreateCircle => 'Create a circle';

  @override
  String scCardSubtitle(Object count, Object amount, Object frequency) {
    return '$count members · $amount $frequency';
  }

  @override
  String get scPerRound => 'per round';

  @override
  String scFinished(Object rounds) {
    return 'Circle finished ✔ — $rounds rounds';
  }

  @override
  String scCurrentRound(Object round, Object rounds, Object name, Object date) {
    return 'Round $round of $rounds: $name · $date';
  }

  @override
  String get scYourTurnNow => 'Your turn now';

  @override
  String scYourTurnOn(Object date) {
    return 'Your turn $date';
  }

  @override
  String get scWeekly => 'weekly';

  @override
  String get scBiweekly => 'every 2 weeks';

  @override
  String get scMonthly => 'monthly';

  @override
  String get scInvalidCode => 'The code is wrong or has expired';

  @override
  String get scJoinTitle => 'Join a circle';

  @override
  String get scJoinNeedsLogin =>
      'Shared circles are tied to your account: once signed in, you pick your name from the members and see your turn and payments on your phone.';

  @override
  String get scSignIn => 'Sign in';

  @override
  String get scJoinPrompt =>
      'Enter the invite code the circle organizer sent you.';

  @override
  String scOrganizerSuffix(Object name) {
    return ' · organized by $name';
  }

  @override
  String get scWhoAreYou => 'Which member are you?';

  @override
  String get scAlreadyJoined => 'Already joined';

  @override
  String scRoundN(Object round) {
    return 'Round $round';
  }

  @override
  String get scJoinAction => 'Join the circle';

  @override
  String get scMe => 'Me';

  @override
  String get scContactsFailed => 'Couldn\'t open your contacts';

  @override
  String get scNoMorePeople => 'No more people in your People list';

  @override
  String get scAdd => 'Add';

  @override
  String get scShuffled => 'Draw done — the order was shuffled';

  @override
  String get scMemberName => 'Member name';

  @override
  String get scSave => 'Save';

  @override
  String get scEditCircle => 'Edit circle';

  @override
  String get scCircleName => 'Circle name';

  @override
  String get scCircleNameHint => 'e.g. Work circle';

  @override
  String get scContribution => 'Contribution per member';

  @override
  String get scFirstRoundDate => 'First round date';

  @override
  String scFormSummary(Object rounds, Object pot, Object date) {
    return '$rounds rounds · each round pays $pot · last round $date';
  }

  @override
  String scMembersInOrder(Object count) {
    return 'Members in payout order ($count)';
  }

  @override
  String get scDraw => 'Draw';

  @override
  String get scReorderHint => 'Drag ⠿ to reorder · tap a member to rename';

  @override
  String get scReorderWarning =>
      'Note: reordering after payments are recorded changes who owns each round.';

  @override
  String get scThisIsMe => 'This is me';

  @override
  String get scRemove => 'Remove';

  @override
  String get scNewMemberHint => 'New member name';

  @override
  String get scFromContacts => 'From contacts';

  @override
  String get scFromPeople => 'From People';

  @override
  String get scRemindMe => 'Remind me of payment and payout dates';

  @override
  String get scNotesOptional => 'Notes (optional)';

  @override
  String get scCreateAction => 'Create circle';

  @override
  String get scSaveChanges => 'Save changes';

  @override
  String get scNotFound => 'Circle not found';

  @override
  String get scInviteMembers => 'Invite members';

  @override
  String get scShareSummary => 'Share summary';

  @override
  String get scEdit => 'Edit';

  @override
  String get scLeaveCircle => 'Leave circle';

  @override
  String get scDeleteCircle => 'Delete circle';

  @override
  String get scRounds => 'Rounds';

  @override
  String get scLeaveConfirmTitle => 'Leave this circle?';

  @override
  String get scDeleteConfirmTitle => 'Delete this circle?';

  @override
  String scLeaveConfirmBody(Object name) {
    return '\"$name\" will be removed from your device. The circle stays with the organizer and other members.';
  }

  @override
  String scDeleteSharedBody(Object name) {
    return '\"$name\" and its payment history will be deleted for all members. Transactions you recorded in Money are kept.';
  }

  @override
  String scDeleteBody(Object name) {
    return '\"$name\" and its payment history will be deleted. Transactions you recorded in Money are kept.';
  }

  @override
  String get scLeave => 'Leave';

  @override
  String get scDelete => 'Delete';

  @override
  String get scSharedOrganizer =>
      'Shared circle — you\'re the organizer. Members see updates on their devices.';

  @override
  String get scSharedRemoved =>
      'Shared circle — your spot was removed. You can leave it.';

  @override
  String get scSharedMember =>
      'Shared circle — you can mark your own payment; everything else is up to the organizer.';

  @override
  String get scShareTitle => 'Share the circle with members';

  @override
  String get scShareNeedsLogin =>
      'To let every member see the circle and their payments on their own phone, sign in first. Meanwhile you can share a text summary.';

  @override
  String get scLater => 'Later';

  @override
  String get scInviteHowTo =>
      'Each member opens Thimmah → Savings circles → \"Join with code\" and picks their name from the list.';

  @override
  String get scRetry => 'Try again';

  @override
  String get scValid7Days => 'Valid for 7 days';

  @override
  String get scSendInvite => 'Send invite';

  @override
  String scInviteMessage(Object name, Object code) {
    return 'Join the \"$name\" savings circle on Thimmah.\nInvite code: $code\nOr open: thimmah://app/circles/join?code=$code';
  }

  @override
  String get scNewCode => 'New code';

  @override
  String get scPotPerRound => 'Payout per round';

  @override
  String get scStatContribution => 'Contribution';

  @override
  String get scStatProgress => 'Progress';

  @override
  String get scStatMyTurn => 'My turn';

  @override
  String get scYourPayout => 'It\'s your payout 🎉';

  @override
  String scRecipient(Object name) {
    return 'Paid out to: $name';
  }

  @override
  String scPaidCount(Object paid, Object total) {
    return '$paid of $total paid';
  }

  @override
  String get scUnmarkAll => 'Unmark all';

  @override
  String get scMarkAllPaid => 'Mark all as paid';

  @override
  String get scRoundPaidOut => 'This round\'s payout was handed over';

  @override
  String get scOrganizerConfirmsPayout => 'The organizer confirms the payout';

  @override
  String get scPaidOutToYouUndo => 'Payout received (undo)';

  @override
  String scPaidOutToUndo(Object name) {
    return 'Paid out to $name (undo)';
  }

  @override
  String get scIReceivedPayout => 'I received the payout';

  @override
  String scHandedOver(Object amount, Object name) {
    return 'Handed $amount to $name';
  }

  @override
  String scNameIsMe(Object name) {
    return '$name (me)';
  }

  @override
  String get scPaid => 'Paid';

  @override
  String get scNotPaidYet => 'Not paid yet';

  @override
  String get scRemindToPay => 'Payment reminder';

  @override
  String scReminderMessage(
    Object name,
    Object circle,
    Object round,
    Object amount,
  ) {
    return 'Hi $name, a reminder about your \"$circle\" circle payment (round $round): $amount';
  }

  @override
  String get scRecordPayoutTitle => 'Record the payout in Money?';

  @override
  String get scRecordPaymentTitle => 'Record your payment in Money?';

  @override
  String scRecordIncomeBody(Object amount, Object category) {
    return 'Income of $amount under the \"$category\" category.';
  }

  @override
  String scRecordExpenseBody(Object amount, Object category) {
    return 'Expense of $amount under the \"$category\" category.';
  }

  @override
  String get scNo => 'No';

  @override
  String get scRecordedInMoney => 'Recorded in Money';

  @override
  String scEventMyPayment(Object round) {
    return 'Your payment · round $round';
  }

  @override
  String get scEventMyPayout => 'Your payout';

  @override
  String scNotePayout(Object name) {
    return 'Circle payout: $name';
  }

  @override
  String scNotePayment(Object name, Object round) {
    return 'Circle payment: $name (round $round)';
  }

  @override
  String scReminderPayTitle(Object name) {
    return '\"$name\" circle payment';
  }

  @override
  String scReminderPayBody(Object round) {
    return 'Your payment is due today (round $round)';
  }

  @override
  String scReminderPayoutTitle(Object name) {
    return '\"$name\" circle';
  }

  @override
  String get scReminderMyPayoutBody =>
      'Today it\'s your turn to receive the payout 🎉';

  @override
  String scReminderPayoutBody(Object name) {
    return 'Today is $name\'s payout';
  }

  @override
  String get subsTitle => 'Subscriptions';

  @override
  String get subsPerMonth => 'Per month';

  @override
  String get subsPerYear => 'Per year';

  @override
  String subsActiveCount(Object count) {
    return '$count active';
  }

  @override
  String subsActiveWithWeek(Object count, Object amount) {
    return '$count active · $amount this week';
  }

  @override
  String get subsYours => 'Your subscriptions';

  @override
  String get subsPaused => 'Paused';

  @override
  String get subsPause => 'Pause';

  @override
  String get subsResume => 'Resume';

  @override
  String get subsPausedLabel => 'Paused';

  @override
  String get subsDueToday => 'Today';

  @override
  String subsDueInDays(Object days) {
    return 'in $days days';
  }

  @override
  String get subsEmptyTitle => 'No subscriptions';

  @override
  String get subsEmptyBody =>
      'Add Netflix, Spotify, the gym… and we\'ll remind you before each renewal.';

  @override
  String get subsNameHint => 'e.g. Netflix';

  @override
  String get subsNextRenewal => 'Next renewal';

  @override
  String get recurrenceDailyShort => 'Daily';

  @override
  String get recurrenceWeeklyShort => 'Weekly';

  @override
  String get recurrenceMonthlyShort => 'Monthly';

  @override
  String get recurrenceYearlyShort => 'Yearly';

  @override
  String get instTitle => 'Installments';

  @override
  String get instLabel => 'Installment';

  @override
  String get instAdd => 'Add installment';

  @override
  String get instEdit => 'Edit installment';

  @override
  String get instMonthlyTotal => 'Monthly installments';

  @override
  String instDropsTo(Object amount, Object months) {
    return 'Drops to $amount in $months months';
  }

  @override
  String get instRemaining => 'Remaining';

  @override
  String get instActive => 'Active';

  @override
  String get instComingUp => 'Coming up';

  @override
  String get instYours => 'Your installments';

  @override
  String get instFinishedSection => 'Completed';

  @override
  String get instFinished => 'Completed';

  @override
  String instOverdueDays(Object days) {
    return '$days days overdue';
  }

  @override
  String instPaidOf(Object paid, Object total) {
    return '$paid of $total payments';
  }

  @override
  String instPaymentOf(Object index, Object total) {
    return 'Payment $index of $total';
  }

  @override
  String get instEmptyTitle => 'All your installments in one place';

  @override
  String get instEmptyBody =>
      'Phone on installments, Tabby, Tamara, a loan… add them and we\'ll remind you before each payment and track what\'s left.';

  @override
  String get instNotFound => 'Installment not found';

  @override
  String instPaidVia(Object provider) {
    return 'Paid to $provider';
  }

  @override
  String get instAllPaid => 'Fully paid 🎉';

  @override
  String instNextDue(Object when) {
    return 'Next payment: $when';
  }

  @override
  String get instTotalCost => 'Total';

  @override
  String get instRemainingPayments => 'Payments left';

  @override
  String instExpectedEnd(Object date) {
    return 'Expected to finish: $date';
  }

  @override
  String get instFirstPayment => 'First payment';

  @override
  String get instLastPayment => 'Last payment';

  @override
  String instMarkPaid(Object number) {
    return 'I paid payment $number';
  }

  @override
  String get instUndoLast => 'Undo last payment';

  @override
  String instRecordExpense(Object amount) {
    return 'Record $amount as an expense in Money';
  }

  @override
  String get instDeleteTitle => 'Delete installment?';

  @override
  String instDeleteBody(Object name) {
    return '\"$name\" will be deleted. Transactions you recorded in Money are kept.';
  }

  @override
  String get instWhatFor => 'What is it for?';

  @override
  String get instWhatForHint => 'e.g. iPhone 17 Pro';

  @override
  String get instProvider => 'Provider (optional)';

  @override
  String get instProviderHint => 'Tabby, your bank, the store…';

  @override
  String get instMonthlyAmount => 'Monthly payment';

  @override
  String get instTotalPayments => 'Number of payments';

  @override
  String get instAlreadyPaid => 'Already paid';

  @override
  String instFormSummary(Object total, Object remaining, Object date) {
    return 'Total $total · $remaining left · last payment $date';
  }

  @override
  String get instPaysFrom => 'Paid from account';

  @override
  String get instNoAccount => 'No specific account';

  @override
  String get instRemindMe => 'Remind me of each payment';

  @override
  String instTransactionNote(Object name, Object number, Object total) {
    return 'Installment: $name ($number/$total)';
  }

  @override
  String instReminderTitle(Object name) {
    return '\"$name\" installment';
  }

  @override
  String instReminderBody(Object number, Object total, Object amount) {
    return 'Payment $number of $total is due today ($amount)';
  }

  @override
  String get goalNotFound => 'Goal not found';

  @override
  String goalOfWithDays(Object target, Object days) {
    return 'of $target · $days days left';
  }

  @override
  String goalOfDeadlinePassed(Object target) {
    return 'of $target · deadline passed';
  }

  @override
  String get goalAddMoney => 'Add money';

  @override
  String get goalWithdraw => 'Withdraw';

  @override
  String goalNeedMonthly(Object amount) {
    return 'You need $amount a month to make it';
  }

  @override
  String get goalReached => 'Goal reached 🎉';

  @override
  String get goalReachedShort => 'Reached';

  @override
  String get goalBalanceOverTime => 'What you\'ve saved';

  @override
  String get goalContributions => 'Contributions';

  @override
  String get goalNoContributions =>
      'Money you add to this goal will show up here.';

  @override
  String goalAddTitle(Object name) {
    return 'Add to \"$name\"';
  }

  @override
  String goalWithdrawTitle(Object name) {
    return 'Withdraw from \"$name\"';
  }

  @override
  String goalMonthlyChip(Object amount) {
    return 'Monthly $amount';
  }

  @override
  String get goalEditTitle => 'Edit goal';

  @override
  String get goalDeadline => 'Deadline';

  @override
  String goalDeleteBody(Object name) {
    return '\"$name\" and its contribution history will be deleted.';
  }

  @override
  String get goalsTotalSaved => 'Total saved';

  @override
  String goalsPercentOf(Object percent, Object target) {
    return '$percent% of $target';
  }

  @override
  String get goalsYours => 'Your goals';

  @override
  String get goalsEmptyTitle => 'Start with a goal';

  @override
  String get goalsEmptyBody =>
      'A car, a trip, an emergency fund… set the amount and date and we\'ll tell you how much to put aside each month.';

  @override
  String goalsRowProgress(Object saved, Object target) {
    return '$saved of $target';
  }

  @override
  String goalDaysLeft(Object days) {
    return '$days days left';
  }

  @override
  String get goalOverdue => 'Overdue';

  @override
  String get pcHeroEyebrow => 'Automatic tracking';

  @override
  String get pcHeroLine1 => 'Every transaction.';

  @override
  String get pcHeroLine2 => 'Recorded automatically.';

  @override
  String get pcHeroBody =>
      'A bank message or a phone payment? It lands here ready — you just confirm.';

  @override
  String get pcSourceSms => 'Bank SMS';

  @override
  String get pcSourceBankApps => 'Bank & wallet apps';

  @override
  String get pcSourceApplePay => 'Apple Pay';

  @override
  String get pcSourcePaste => 'Manual paste';

  @override
  String get pcBankAppsToggle => 'Bank & wallet app notifications';

  @override
  String get pcBankAppsHint =>
      'Also capture notifications from your bank or wallet app, not just SMS. Only notifications with an amount and payment words are kept.';

  @override
  String get pcApplePayTitle => 'Apple Pay purchases automatically';

  @override
  String get pcApplePaySteps =>
      'In Shortcuts → New Automation → \"Transaction\" (iOS 17+), pick your cards → \"Run Immediately\", then add \"Record Apple Pay purchase\" with Amount = \"Amount\" and Merchant = \"Merchant\".';

  @override
  String spentToday(Object amount) {
    return 'Today $amount';
  }

  @override
  String get scJoinSignedOutTitle => 'Sign in first';

  @override
  String get scCloudOffTitle => 'Sharing is off for now';

  @override
  String get scCloudOffBody =>
      'Shared circles need cloud sync, which is turned off in this version. You can still run your circle on this phone and share its summary by message.';

  @override
  String get scOk => 'OK';

  @override
  String get pcGuideTitle => 'Set up capture on iPhone';

  @override
  String get pcGuideOpenShortcuts => 'Open Shortcuts';

  @override
  String get pcGuideOpenFailed =>
      'Couldn\'t open Shortcuts. Open it from your Home Screen.';

  @override
  String get pcGuideFlowMessages => 'Bank messages';

  @override
  String get pcGuideFlowApplePay => 'Apple Pay';

  @override
  String pcGuideStepOf(Object current, Object total) {
    return 'Step $current of $total';
  }

  @override
  String get pcGuideBack => 'Back';

  @override
  String get pcGuideNext => 'Next';

  @override
  String get pcGuideDone => 'All done';

  @override
  String get pcGuideCta => 'Step-by-step guide';

  @override
  String get pcGuideApplePayCta => 'Apple Pay guide';

  @override
  String get pcGuideApplePayShort =>
      'Every Apple Pay purchase gets added on its own, with the amount and merchant (iOS 17+).';

  @override
  String get pcGuideOpenTitle => 'Open the Shortcuts app';

  @override
  String get pcGuideOpenBody =>
      'It\'s Apple\'s built-in app. At the bottom, pick the Automation tab. Can\'t find it? It\'s free on the App Store.';

  @override
  String get pcGuideNewTitle => 'Create a new automation';

  @override
  String get pcGuideNewBody =>
      'Tap + at the top, or New Automation if it\'s your first one.';

  @override
  String get pcGuideMsgTriggerTitle => 'Choose Message';

  @override
  String get pcGuideMsgTriggerBody =>
      'Scroll down until you find Message and tap it.';

  @override
  String get pcGuideMsgContainsTitle => 'Set what the message contains';

  @override
  String get pcGuideMsgContainsBody =>
      'Under Message Contains, type a word that shows up in every message from your bank, like \"JOD\". Then tap Next.\nNeed more than one word? Make one automation per word. If one message triggers two automations, Thimmah ignores the duplicate.';

  @override
  String get pcGuideCopyKeyword => 'Copy a word and paste it there:';

  @override
  String pcGuideCopied(Object keyword) {
    return 'Copied \"$keyword\"';
  }

  @override
  String get pcGuideRunTitle => 'Make it run on its own';

  @override
  String get pcGuideRunBody =>
      'Choose Run Immediately, and turn off Notify When Run if you don\'t want an alert every time. Then tap Next.\nThis needs iOS 17 or later.';

  @override
  String get pcGuideMsgActionTitle => 'Add “Record payment message”';

  @override
  String get pcGuideMsgActionBody =>
      'Choose New Blank Automation → Add Action, search for “Thimmah” and pick “Record payment message”.';

  @override
  String get pcGuideMsgInputTitle => 'Pass the message text to Thimmah';

  @override
  String get pcGuideMsgInputBody =>
      'Tap the blue “Message” word in the action and choose Shortcut Input. Then tap Done at the top.';

  @override
  String get pcGuideReadyTitle => 'You\'re all set!';

  @override
  String get pcGuideMsgReadyBody =>
      'From now on, every bank message with that word lands in Payment messages on its own. You just confirm it when you open Thimmah. Nothing is recorded before you confirm.';

  @override
  String get pcGuidePayTriggerTitle => 'Choose Transaction';

  @override
  String get pcGuidePayTriggerBody =>
      'Scroll down and choose Transaction. It runs every time you pay with Apple Pay from Wallet.';

  @override
  String get pcGuidePayCardsTitle => 'Pick your cards';

  @override
  String get pcGuidePayCardsBody =>
      'Under Card, pick the cards you want to track and leave the rest as Any. Then tap Next.';

  @override
  String get pcGuidePayActionTitle => 'Add “Record Apple Pay purchase”';

  @override
  String get pcGuidePayActionBody =>
      'Choose New Blank Automation → Add Action, search for “Thimmah” and pick “Record Apple Pay purchase”.';

  @override
  String get pcGuidePayInputTitle => 'Fill in amount and merchant';

  @override
  String get pcGuidePayInputBody =>
      'Tap Amount → Shortcut Input → choose Amount. Do the same for Merchant → Merchant. Then tap Done.';

  @override
  String get pcGuidePayReadyBody =>
      'From now on, every Apple Pay purchase lands in Payment messages with the amount and merchant. You just confirm it.';

  @override
  String get proAvailableWith => 'Available with Thimmah Pro';

  @override
  String get proFeatureOff => 'This feature is currently off';

  @override
  String get proLearnMore => 'See Thimmah Pro';

  @override
  String get proWhatYouGet => 'What you get with Pro';

  @override
  String get proFreeStaysFree =>
      'Expenses, debts, bills, installments, goals and savings circles stay free. Your data is yours, subscribed or not.';

  @override
  String get proPerYear => 'per year';

  @override
  String get proPerMonth => 'per month';

  @override
  String proMonthlyEquivalent(Object price) {
    return '$price per month';
  }

  @override
  String proSave(Object percent) {
    return 'Save $percent%';
  }

  @override
  String proTrialFree(Object days) {
    return 'First $days days free';
  }

  @override
  String proStartTrial(Object days) {
    return 'Try $days days free';
  }

  @override
  String proTermsTrial(Object days, Object price, Object period) {
    return 'Free for $days days, then $price $period. Renews automatically unless cancelled at least 24 hours before the period ends. Cancel anytime in your store settings.';
  }

  @override
  String proTerms(Object price, Object period) {
    return '$price $period. Renews automatically unless cancelled at least 24 hours before the period ends. Cancel anytime in your store settings.';
  }

  @override
  String get proTermsLink => 'Terms of use';

  @override
  String get proPrivacyLink => 'Privacy policy';

  @override
  String get pcPasteFree => 'Paste a bank message (free)';

  @override
  String get pcEmptyBodyFree =>
      'Paste any bank message and we\'ll pull out the amount and merchant for you to confirm.';

  @override
  String get pfCloudSyncTitle => 'Cloud sync';

  @override
  String get pfCloudSyncDesc =>
      'Edit on one device and see it on the others right away';

  @override
  String get pfMultiDeviceTitle => 'Multiple devices';

  @override
  String get pfMultiDeviceDesc => 'The same data on your phone and tablet';

  @override
  String get pfAdvancedReportsTitle => 'Advanced reports';

  @override
  String get pfAdvancedReportsDesc =>
      'Monthly and yearly reports that show where your money went';

  @override
  String get pfPdfExportTitle => 'PDF reports';

  @override
  String get pfPdfExportDesc => 'Export a clean statement, ready to share';

  @override
  String get pfCsvExportTitle => 'CSV and Excel export';

  @override
  String get pfCsvExportDesc => 'Open your data in any spreadsheet app';

  @override
  String get pfAdvancedFiltersTitle => 'Tags and advanced filters';

  @override
  String get pfAdvancedFiltersDesc =>
      'Tag your records and search them precisely';

  @override
  String get pfDebtPlannerTitle => 'Debt payoff plan';

  @override
  String get pfDebtPlannerDesc =>
      'Order your payments and see how many months until you\'re debt-free';

  @override
  String get pfForecastingTitle => 'Cash flow forecast';

  @override
  String get pfForecastingDesc =>
      'See your expected balance based on known commitments';

  @override
  String get pfNetWorthHistoryTitle => 'Net position trend';

  @override
  String get pfNetWorthHistoryDesc => 'Follow your net position month by month';

  @override
  String get pfSharedThimmahTitle => 'Shared debts';

  @override
  String get pfSharedThimmahDesc =>
      'A debt shared with someone else, updated for both of you';

  @override
  String get pfReceiptCaptureTitle => 'Receipt scanning';

  @override
  String get pfReceiptCaptureDesc =>
      'Snap a receipt and the merchant, amount and date are read for you';

  @override
  String get pfAutoCaptureTitle => 'Automatic capture';

  @override
  String get pfAutoCaptureDesc =>
      'Bank messages and Apple Pay land in Thimmah ready — you just confirm';

  @override
  String get purchasePending =>
      'Your payment is waiting for approval. Pro turns on by itself once it goes through.';
}
