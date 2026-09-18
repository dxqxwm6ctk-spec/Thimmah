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
}
