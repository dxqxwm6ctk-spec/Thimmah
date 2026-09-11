import 'package:flutter/material.dart';

enum AccountType { cash, bank, wallet, savings, other }
enum FinanceTransactionType { income, expense, transfer, debt, payment }
enum FinanceCategoryType { income, expense, both }
enum Recurrence { daily, weekly, monthly, yearly }

class FinanceCategory {
  const FinanceCategory({required this.id, required this.name, required this.iconCode, required this.type, this.parentId, this.active = true});
  final String id;
  final String name;
  final int iconCode;
  final FinanceCategoryType type;
  final String? parentId;
  final bool active;
  IconData get icon => Icons.category_outlined;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'iconCode': iconCode, 'type': type.name, 'parentId': parentId, 'active': active};
  factory FinanceCategory.fromJson(Map<String, dynamic> json) => FinanceCategory(id: json['id'] as String, name: json['name'] as String, iconCode: json['iconCode'] as int, type: FinanceCategoryType.values.byName(json['type'] as String), parentId: json['parentId'] as String?, active: json['active'] as bool? ?? true);
}

class Account {
  const Account({required this.id, required this.name, required this.type, required this.currency, required this.openingBalance, this.active = true});
  final String id;
  final String name;
  final AccountType type;
  final String currency;
  final double openingBalance;
  final bool active;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'type': type.name, 'currency': currency, 'openingBalance': openingBalance, 'active': active};
  factory Account.fromJson(Map<String, dynamic> json) => Account(id: json['id'] as String, name: json['name'] as String, type: AccountType.values.byName(json['type'] as String), currency: json['currency'] as String? ?? 'JOD', openingBalance: (json['openingBalance'] as num? ?? 0).toDouble(), active: json['active'] as bool? ?? true);
}

class FinanceTransaction {
  const FinanceTransaction({required this.id, required this.amount, required this.type, required this.categoryId, required this.accountId, required this.date, this.note = '', this.toAccountId, this.personId, this.createdAt});
  final String id;
  final double amount;
  final FinanceTransactionType type;
  final String categoryId;
  final String accountId;
  final DateTime date;
  final String note;
  final String? toAccountId;
  final String? personId;
  final DateTime? createdAt;
  Map<String, dynamic> toJson() => {'id': id, 'amount': amount, 'type': type.name, 'categoryId': categoryId, 'accountId': accountId, 'date': date.toIso8601String(), 'note': note, 'toAccountId': toAccountId, 'personId': personId, 'createdAt': (createdAt ?? date).toIso8601String()};
  factory FinanceTransaction.fromJson(Map<String, dynamic> json) => FinanceTransaction(id: json['id'] as String, amount: (json['amount'] as num).toDouble(), type: FinanceTransactionType.values.byName(json['type'] as String), categoryId: json['categoryId'] as String, accountId: json['accountId'] as String, date: DateTime.parse(json['date'] as String), note: json['note'] as String? ?? '', toAccountId: json['toAccountId'] as String?, personId: json['personId'] as String?, createdAt: json['createdAt'] == null ? null : DateTime.parse(json['createdAt'] as String));
}

class Bill {
  const Bill({required this.id, required this.name, required this.amount, required this.dueDate, required this.categoryId, required this.accountId, this.recurrence, this.paid = false, this.reminderEnabled = false, this.note = ''});
  final String id; final String name; final double amount; final DateTime dueDate; final String categoryId; final String accountId; final Recurrence? recurrence; final bool paid; final bool reminderEnabled; final String note;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'amount': amount, 'dueDate': dueDate.toIso8601String(), 'categoryId': categoryId, 'accountId': accountId, 'recurrence': recurrence?.name, 'paid': paid, 'reminderEnabled': reminderEnabled, 'note': note};
  factory Bill.fromJson(Map<String, dynamic> json) => Bill(id: json['id'] as String, name: json['name'] as String, amount: (json['amount'] as num).toDouble(), dueDate: DateTime.parse(json['dueDate'] as String), categoryId: json['categoryId'] as String, accountId: json['accountId'] as String, recurrence: json['recurrence'] == null ? null : Recurrence.values.byName(json['recurrence'] as String), paid: json['paid'] as bool? ?? false, reminderEnabled: json['reminderEnabled'] as bool? ?? false, note: json['note'] as String? ?? '');
}

class Subscription {
  const Subscription({required this.id, required this.name, required this.amount, required this.nextPayment, required this.categoryId, required this.accountId, required this.recurrence, this.active = true});
  final String id; final String name; final double amount; final DateTime nextPayment; final String categoryId; final String accountId; final Recurrence recurrence; final bool active;
  double get monthlyCost => switch (recurrence) { Recurrence.daily => amount * 30, Recurrence.weekly => amount * 4.33, Recurrence.monthly => amount, Recurrence.yearly => amount / 12 };
  double get yearlyCost => monthlyCost * 12;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'amount': amount, 'nextPayment': nextPayment.toIso8601String(), 'categoryId': categoryId, 'accountId': accountId, 'recurrence': recurrence.name, 'active': active};
  factory Subscription.fromJson(Map<String, dynamic> json) => Subscription(id: json['id'] as String, name: json['name'] as String, amount: (json['amount'] as num).toDouble(), nextPayment: DateTime.parse(json['nextPayment'] as String), categoryId: json['categoryId'] as String, accountId: json['accountId'] as String, recurrence: Recurrence.values.byName(json['recurrence'] as String), active: json['active'] as bool? ?? true);
}

class Budget {
  const Budget({required this.id, required this.categoryId, required this.amount, required this.month});
  final String id; final String categoryId; final double amount; final DateTime month;
  Map<String, dynamic> toJson() => {'id': id, 'categoryId': categoryId, 'amount': amount, 'month': month.toIso8601String()};
  factory Budget.fromJson(Map<String, dynamic> json) => Budget(id: json['id'] as String, categoryId: json['categoryId'] as String, amount: (json['amount'] as num).toDouble(), month: DateTime.parse(json['month'] as String));
}

class Goal {
  const Goal({required this.id, required this.name, required this.targetAmount, required this.currentAmount, required this.deadline, this.description = ''});
  final String id; final String name; final double targetAmount; final double currentAmount; final DateTime deadline; final String description;
  double get remaining => (targetAmount - currentAmount).clamp(0, double.infinity);
  double get progress => targetAmount <= 0 ? 0 : (currentAmount / targetAmount).clamp(0, 1);
  double get requiredMonthly => remaining <= 0 ? 0 : remaining / ((deadline.year - DateTime.now().year) * 12 + deadline.month - DateTime.now().month).clamp(1, 120);
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'targetAmount': targetAmount, 'currentAmount': currentAmount, 'deadline': deadline.toIso8601String(), 'description': description};
  factory Goal.fromJson(Map<String, dynamic> json) => Goal(id: json['id'] as String, name: json['name'] as String, targetAmount: (json['targetAmount'] as num).toDouble(), currentAmount: (json['currentAmount'] as num).toDouble(), deadline: DateTime.parse(json['deadline'] as String), description: json['description'] as String? ?? '');
}

class FinanceSnapshot {
  const FinanceSnapshot({this.accounts = const [], this.transactions = const [], this.categories = const [], this.bills = const [], this.subscriptions = const [], this.budgets = const [], this.goals = const []});
  final List<Account> accounts; final List<FinanceTransaction> transactions; final List<FinanceCategory> categories; final List<Bill> bills; final List<Subscription> subscriptions; final List<Budget> budgets; final List<Goal> goals;

  double balanceFor(String accountId) {
    var balance = accounts.firstWhere((item) => item.id == accountId).openingBalance;
    for (final item in transactions.where((item) => item.accountId == accountId || item.toAccountId == accountId)) {
      if (item.type == FinanceTransactionType.income && item.accountId == accountId) balance += item.amount;
      if (item.type == FinanceTransactionType.expense && item.accountId == accountId) balance -= item.amount;
      if (item.type == FinanceTransactionType.transfer) balance += item.toAccountId == accountId ? item.amount : -item.amount;
    }
    return balance;
  }

  double get totalBalance => accounts.where((item) => item.active).fold(0, (sum, item) => sum + balanceFor(item.id));
  List<FinanceTransaction> get currentMonthTransactions { final now = DateTime.now(); return transactions.where((item) => item.date.year == now.year && item.date.month == now.month).toList(); }
  double get currentMonthIncome => currentMonthTransactions.where((item) => item.type == FinanceTransactionType.income).fold(0, (sum, item) => sum + item.amount);
  double get currentMonthExpenses => currentMonthTransactions.where((item) => item.type == FinanceTransactionType.expense).fold(0, (sum, item) => sum + item.amount);
  double get netCashFlow => currentMonthIncome - currentMonthExpenses;
  double get monthlySubscriptions => subscriptions.where((item) => item.active).fold(0, (sum, item) => sum + item.monthlyCost);
  int get upcomingBills => bills.where((item) => !item.paid && item.dueDate.isAfter(DateTime.now())).length;

  Map<String, dynamic> toJson() => {'version': 1, 'accounts': accounts.map((item) => item.toJson()).toList(), 'transactions': transactions.map((item) => item.toJson()).toList(), 'categories': categories.map((item) => item.toJson()).toList(), 'bills': bills.map((item) => item.toJson()).toList(), 'subscriptions': subscriptions.map((item) => item.toJson()).toList(), 'budgets': budgets.map((item) => item.toJson()).toList(), 'goals': goals.map((item) => item.toJson()).toList()};
  factory FinanceSnapshot.fromJson(Map<String, dynamic> json) => FinanceSnapshot(accounts: _list(json['accounts'], Account.fromJson), transactions: _list(json['transactions'], FinanceTransaction.fromJson), categories: _list(json['categories'], FinanceCategory.fromJson), bills: _list(json['bills'], Bill.fromJson), subscriptions: _list(json['subscriptions'], Subscription.fromJson), budgets: _list(json['budgets'], Budget.fromJson), goals: _list(json['goals'], Goal.fromJson));
}

List<T> _list<T>(dynamic value, T Function(Map<String, dynamic>) fromJson) => (value as List<dynamic>? ?? const []).map((item) => fromJson(Map<String, dynamic>.from(item as Map))).toList();
