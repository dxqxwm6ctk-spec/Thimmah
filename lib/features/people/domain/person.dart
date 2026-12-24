import '../../../core/data/legacy_note_repair.dart';
import 'package:material_ui/material_ui.dart';

enum DebtDirection { owedToMe, owedByMe }

enum TransactionKind { debt, payment }

/// يقرأ الطابع الزمني أياً كان مصدره.
///
/// مصدر البيانات قد يرجّع نصاً أو `DateTime`، بينما
/// التخزين المحلي والنسخ الاحتياطية بترجّع نصاً ISO. بلا هالتطبيع بينهار
/// التحميل من السحابة بـ"type 'Timestamp' is not a subtype of type 'String'".
DateTime? _readTimestamp(dynamic value) {
  if (value == null) return null;
  if (value is DateTime) return value;
  if (value is String) return DateTime.tryParse(value);
  // Supports timestamp-like values without coupling the domain model to a backend SDK.
  // حتى تظل طبقة النماذج مستقلة عن مزود التخزين.
  try {
    final converted = (value as dynamic).toDate();
    if (converted is DateTime) return converted;
  } catch (_) {}
  return null;
}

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
    this.updatedAt,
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

  /// وقت آخر تعديل — أساس الكشف عن التعارض عند التحرير من جهازين.
  /// اختياري (`null`) للسجلات القديمة اللي انكتبت قبل هالحقل.
  final DateTime? updatedAt;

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
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory DebtTransaction.fromJson(Map<String, dynamic> json) => DebtTransaction(
        id: json['id'] as String,
        note: repairLegacyNote(json['note'] as String? ?? 'دين جديد'),
        amount: (json['amount'] as num).toDouble(),
        date: _readTimestamp(json['date']) ?? DateTime.now(),
        direction: DebtDirection.values.byName(json['direction'] as String),
        kind: TransactionKind.values.byName(json['kind'] as String? ?? 'debt'),
          dueDate: _readTimestamp(json['dueDate']),
          reminderAt: _readTimestamp(json['reminderAt']),
          reminderEnabled: json['reminderEnabled'] as bool? ?? false,
          updatedAt: _readTimestamp(json['updatedAt']),
      );

        DebtTransaction copyWith({String? note, double? amount, DateTime? dueDate, DateTime? reminderAt, bool? reminderEnabled, DateTime? updatedAt, bool clearDueDate = false, bool clearReminderAt = false}) => DebtTransaction(id: id, note: note ?? this.note, amount: amount ?? this.amount, date: date, direction: direction, kind: kind, dueDate: clearDueDate ? null : dueDate ?? this.dueDate, reminderAt: clearReminderAt ? null : reminderAt ?? this.reminderAt, reminderEnabled: reminderEnabled ?? this.reminderEnabled, updatedAt: updatedAt ?? this.updatedAt);
}

class Person {
  Person({
    required this.id,
    required this.name,
    required this.initials,
    required this.colorValue,
    required this.transactions,
    this.updatedAt,
  });

  final String id;
  String name;
  String initials;
  int colorValue;
  final List<DebtTransaction> transactions;

  /// وقت آخر تعديل على بيانات الشخص نفسه (لا معاملاته).
  /// `null` للسجلات القديمة.
  DateTime? updatedAt;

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
        'updatedAt': updatedAt?.toIso8601String(),
      };

  factory Person.fromJson(Map<String, dynamic> json) => Person(
        id: json['id'] as String,
        name: json['name'] as String,
        initials: json['initials'] as String,
        colorValue: json['colorValue'] as int,
        transactions: (json['transactions'] as List<dynamic>? ?? const [])
            .map((item) => DebtTransaction.fromJson(Map<String, dynamic>.from(item as Map)))
            .toList(),
        updatedAt: _readTimestamp(json['updatedAt']),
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
