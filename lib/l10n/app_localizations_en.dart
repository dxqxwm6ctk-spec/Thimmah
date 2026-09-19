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
  String get addAccount => 'Add account';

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
}
