import 'package:flutter/material.dart';

enum DebtDirection { owedToMe, owedByMe }

enum TransactionKind { debt, payment }

class DebtTransaction {
  const DebtTransaction({
    required this.id,
    required this.note,
    required this.amount,
    required this.date,
    required this.direction,
    this.kind = TransactionKind.debt,
    this.dueDate,
    this.reminderAt,
    this.reminderEnabled = false,
  });

  final String id;
  final String note;
  final double amount;
  final DateTime date;
  final DebtDirection direction;
  final TransactionKind kind;
  final DateTime? dueDate;
  final DateTime? reminderAt;
  final bool reminderEnabled;

  double get signedAmount {
    final debtSign = direction == DebtDirection.owedToMe ? 1 : -1;
    return kind == TransactionKind.debt ? amount * debtSign : amount * -debtSign;
  }

  bool get isPositive => signedAmount >= 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'note': note,
        'amount': amount,
        'date': date.toIso8601String(),
        'direction': direction.name,
        'kind': kind.name,
        'dueDate': dueDate?.toIso8601String(),
        'reminderAt': reminderAt?.toIso8601String(),
        'reminderEnabled': reminderEnabled,
      };

  factory DebtTransaction.fromJson(Map<String, dynamic> json) => DebtTransaction(
        id: json['id'] as String,
        note: json['note'] as String? ?? 'دين جديد',
        amount: (json['amount'] as num).toDouble(),
        date: DateTime.parse(json['date'] as String),
        direction: DebtDirection.values.byName(json['direction'] as String),
        kind: TransactionKind.values.byName(json['kind'] as String? ?? 'debt'),
          dueDate: json['dueDate'] == null ? null : DateTime.parse(json['dueDate'] as String),
          reminderAt: json['reminderAt'] == null ? null : DateTime.parse(json['reminderAt'] as String),
          reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      );

        DebtTransaction copyWith({DateTime? dueDate, DateTime? reminderAt, bool? reminderEnabled, bool clearDueDate = false, bool clearReminderAt = false}) => DebtTransaction(id: id, note: note, amount: amount, date: date, direction: direction, kind: kind, dueDate: clearDueDate ? null : dueDate ?? this.dueDate, reminderAt: clearReminderAt ? null : reminderAt ?? this.reminderAt, reminderEnabled: reminderEnabled ?? this.reminderEnabled);
}

class Person {
  Person({
    required this.id,
    required this.name,
    required this.initials,
    required this.colorValue,
    required this.transactions,
  });

  final String id;
  String name;
  String initials;
  int colorValue;
  final List<DebtTransaction> transactions;

  Color get color => Color(colorValue);
  double get balance => transactions.fold(0, (sum, item) => sum + item.signedAmount);
  double get totalDebt => transactions.where((item) => item.kind == TransactionKind.debt).fold(0, (sum, item) => sum + item.amount);
  double get totalPaid => transactions.where((item) => item.kind == TransactionKind.payment).fold(0, (sum, item) => sum + item.amount);
  double get remainingBalance => balance.abs();
  bool get isSettled => remainingBalance < 0.01;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'initials': initials,
        'colorValue': colorValue,
        'transactions': transactions.map((item) => item.toJson()).toList(),
      };

  factory Person.fromJson(Map<String, dynamic> json) => Person(
        id: json['id'] as String,
        name: json['name'] as String,
        initials: json['initials'] as String,
        colorValue: json['colorValue'] as int,
        transactions: (json['transactions'] as List<dynamic>? ?? const [])
            .map((item) => DebtTransaction.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList(),
      );
}

class DebtSummary {
  const DebtSummary({required this.people});
  final List<Person> people;

  double get owedToMe => people.where((person) => person.balance > 0).fold(0, (sum, person) => sum + person.balance);
  double get owedByMe => people.where((person) => person.balance < 0).fold(0, (sum, person) => sum + person.balance.abs());
  double get netBalance => owedToMe - owedByMe;
  double get totalDebt => people.fold(0, (sum, person) => sum + person.totalDebt);
  double get totalPaid => people.fold(0, (sum, person) => sum + person.totalPaid);
  int get settledCount => people.where((person) => person.isSettled).length;
  int get transactionCount => people.fold(0, (sum, person) => sum + person.transactions.length);
  int get activeCount => people.length - settledCount;
}
