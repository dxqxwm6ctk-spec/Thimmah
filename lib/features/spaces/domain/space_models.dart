import 'package:material_ui/material_ui.dart';

/// المساحات المشتركة — دفتر ذمّة جماعي بين أعضاء (رحلة، سكن مشترك،
/// عائلة، أصدقاء، مشروع). كل مصروف يُقسَّم لحظة إضافته، والرصيد بين
/// الأعضاء يُبسَّط تلقائياً لأقل عدد تحويلات (راجع [simplifyDebts]).
///
/// **العلاقة بنظام الذمم الحالي (`Person`/`DebtTransaction`)**: مستقلة
/// تماماً، نفس مبدأ الدَّين المشترك والإيجار المشترك. ما تدفعه العضو
/// يدخل معاملاته الشخصية بـ«المال» كمصروف عادي؛ حصّة الآخرين عليه
/// تُحسب هون فقط، ولا تُنشئ سجلاً بقائمة «الناس» تلقائياً.
enum SpaceKind { trip, flat, family, friends, project, other }

/// طريقة عمل المساحة — القرار الحقيقي الوحيد عند الإنشاء (راجع S2):
/// تقسيم وتسوية لاحقة، أو صندوق مشترك يُسحب منه مباشرة.
enum SpaceMode { splitAndSettle, sharedPot }

enum SpaceMemberRole { admin, member }

/// عضو بحساب فعلي بذمّة، أو ضيف بلا حساب (يُحسب بالتقسيم فوراً ويُدعى
/// لاحقاً — راجع S3). الضيف يتحوّل لعضو عادي (`isGuest = false`) بمجرد
/// ما يقبل الدعوة ويربط حسابه، بلا ما يفقد تاريخه بالمساحة.
class SpaceMember {
  const SpaceMember({
    required this.id,
    required this.name,
    required this.initials,
    required this.colorValue,
    this.userId,
    this.role = SpaceMemberRole.member,
    this.isGuest = false,
    this.potTargetAmount,
    this.joinedAt,
    this.leftAt,
  });

  final String id;
  final String name;
  final String initials;
  final int colorValue;

  /// firebase uid — `null` لعضو محلي بحت (مساحة لا تزال غير مشتركة
  /// فعلياً) أو ضيف لسا ما قبل الدعوة.
  final String? userId;
  final SpaceMemberRole role;
  final bool isGuest;

  /// هدف مساهمة شهرية اختياري بوضع الصندوق (مثلاً مصروف شخصي لطفل،
  /// راجع S10 «كريم · مصروف شخصي»). `null` يعني بلا هدف محدَّد.
  final double? potTargetAmount;
  final DateTime? joinedAt;
  final DateTime? leftAt;

  bool get isActive => leftAt == null;
  bool get isAdmin => role == SpaceMemberRole.admin;

  Color get color => Color(colorValue);

  SpaceMember copyWith({String? name, String? userId, bool clearUserId = false, SpaceMemberRole? role, bool? isGuest, double? potTargetAmount, bool clearPotTarget = false, DateTime? leftAt}) => SpaceMember(
    id: id,
    name: name ?? this.name,
    initials: initials,
    colorValue: colorValue,
    userId: clearUserId ? null : (userId ?? this.userId),
    role: role ?? this.role,
    isGuest: isGuest ?? this.isGuest,
    potTargetAmount: clearPotTarget ? null : (potTargetAmount ?? this.potTargetAmount),
    joinedAt: joinedAt,
    leftAt: leftAt ?? this.leftAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'initials': initials,
    'colorValue': colorValue,
    'userId': userId,
    'role': role.name,
    'isGuest': isGuest,
    'potTargetAmount': potTargetAmount,
    'joinedAt': joinedAt?.toIso8601String(),
    'leftAt': leftAt?.toIso8601String(),
  };

  factory SpaceMember.fromJson(Map<String, dynamic> json) => SpaceMember(
    id: json['id'] as String,
    name: json['name'] as String,
    initials: json['initials'] as String,
    colorValue: json['colorValue'] as int,
    userId: json['userId'] as String?,
    role: SpaceMemberRole.values.byName(json['role'] as String? ?? 'member'),
    isGuest: json['isGuest'] as bool? ?? false,
    potTargetAmount: (json['potTargetAmount'] as num?)?.toDouble(),
    joinedAt: json['joinedAt'] == null ? null : DateTime.tryParse(json['joinedAt'] as String),
    leftAt: json['leftAt'] == null ? null : DateTime.tryParse(json['leftAt'] as String),
  );
}

enum SplitType { equal, exact, shares, forEveryoneElse }

/// حصّة عضو واحد من مصروف — [shares] فقط له معنى بـ[SplitType.shares]
/// (مثلاً زوجان = حصّتان). [amount] هو الناتج النهائي دائماً بعد الحساب،
/// بغض النظر عن طريقة التقسيم — التقرير والعرض يعتمدان عليه فقط.
class ExpenseShare {
  const ExpenseShare({required this.memberId, required this.amount, this.shares = 1});
  final String memberId;
  final double amount;
  final int shares;

  Map<String, dynamic> toJson() => {'memberId': memberId, 'amount': amount, 'shares': shares};
  factory ExpenseShare.fromJson(Map<String, dynamic> json) => ExpenseShare(memberId: json['memberId'] as String, amount: (json['amount'] as num).toDouble(), shares: json['shares'] as int? ?? 1);
}

/// من دفع، وكم — يدعم أكثر من دافع لنفس المصروف (راجع S6).
class ExpensePayer {
  const ExpensePayer({required this.memberId, required this.amount});
  final String memberId;
  final double amount;

  Map<String, dynamic> toJson() => {'memberId': memberId, 'amount': amount};
  factory ExpensePayer.fromJson(Map<String, dynamic> json) => ExpensePayer(memberId: json['memberId'] as String, amount: (json['amount'] as num).toDouble());
}

/// بند واحد من فاتورة مقسومة (راجع S7) — [assignedMemberIds] فاضية
/// تعني "على الكل بالتساوي" (رقاقة «الكل» بالتصميم).
class ReceiptSplitItem {
  const ReceiptSplitItem({required this.id, required this.label, required this.amount, this.assignedMemberIds = const []});
  final String id;
  final String label;
  final double amount;
  final List<String> assignedMemberIds;

  Map<String, dynamic> toJson() => {'id': id, 'label': label, 'amount': amount, 'assignedMemberIds': assignedMemberIds};
  factory ReceiptSplitItem.fromJson(Map<String, dynamic> json) => ReceiptSplitItem(id: json['id'] as String, label: json['label'] as String, amount: (json['amount'] as num).toDouble(), assignedMemberIds: (json['assignedMemberIds'] as List<dynamic>? ?? const []).map((item) => item.toString()).toList());
}

enum ExpenseCategory { food, stay, transport, activities, groceries, utilities, other }

IconData spaceExpenseCategoryIcon(ExpenseCategory category) => switch (category) {
  ExpenseCategory.food => Icons.restaurant_rounded,
  ExpenseCategory.stay => Icons.hotel_rounded,
  ExpenseCategory.transport => Icons.directions_car_rounded,
  ExpenseCategory.activities => Icons.scuba_diving_rounded,
  ExpenseCategory.groceries => Icons.local_grocery_store_rounded,
  ExpenseCategory.utilities => Icons.bolt_rounded,
  ExpenseCategory.other => Icons.receipt_long_rounded,
};

/// مصروف مشترك واحد — القلب الحقيقي للمساحة. [payers] يحدّد مين دفع
/// فعلياً (يدخل معاملاته الشخصية بـ«المال»)، و[shares] يحدّد مين عليه
/// شو (يُنشئ ذمماً داخلية بين الأعضاء). "دفع عن الجميع كهدية" (راجع S4)
/// هو [isGift] = true: مصروف مسجَّل بلا [shares] إطلاقاً — بلا ذمّة.
class SpaceExpense {
  const SpaceExpense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.payers,
    required this.shares,
    this.category = ExpenseCategory.other,
    this.splitType = SplitType.equal,
    this.receiptItems = const [],
    this.taxAndServiceAmount = 0,
    this.isGift = false,
    this.transactionIdByPayer = const {},
    this.createdBy,
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
  });

  final String id;
  final String title;
  final double amount;
  final DateTime date;
  final ExpenseCategory category;
  final List<ExpensePayer> payers;
  final List<ExpenseShare> shares;
  final SplitType splitType;

  /// بنود الفاتورة لو انقسمت من إيصال (S7) — فارغة بأي تقسيم تاني.
  final List<ReceiptSplitItem> receiptItems;
  final double taxAndServiceAmount;

  /// دفعة هدية بلا ذمّة — [shares] لازم فاضية بهالحالة.
  final bool isGift;

  /// معرّف حركة «المال» لكل دافع — يُنشأ عند الحفظ، يُحذف عند حذف
  /// المصروف (نفس نمط `RentPayment.transactionId`).
  final Map<String, String> transactionIdByPayer;

  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// حذف ناعم — يبقى بالسجل لمَن دفع (تدقيق) لكن يُستبعد من كل حساب.
  final DateTime? deletedAt;

  double get totalPaid => payers.fold(0, (sum, item) => sum + item.amount);
  double payerAmount(String memberId) => payers.where((item) => item.memberId == memberId).fold(0, (sum, item) => sum + item.amount);
  double shareAmount(String memberId) => shares.where((item) => item.memberId == memberId).fold(0, (sum, item) => sum + item.amount);

  /// صافي أثر هذا المصروف على رصيد عضو معيّن داخل المساحة — موجب يعني
  /// له عند الباقين، سالب يعني عليه.
  double netFor(String memberId) => payerAmount(memberId) - shareAmount(memberId);

  SpaceExpense copyWith({String? title, double? amount, DateTime? date, ExpenseCategory? category, List<ExpensePayer>? payers, List<ExpenseShare>? shares, SplitType? splitType, List<ReceiptSplitItem>? receiptItems, double? taxAndServiceAmount, Map<String, String>? transactionIdByPayer, DateTime? deletedAt}) => SpaceExpense(
    id: id,
    title: title ?? this.title,
    amount: amount ?? this.amount,
    date: date ?? this.date,
    category: category ?? this.category,
    payers: payers ?? this.payers,
    shares: shares ?? this.shares,
    splitType: splitType ?? this.splitType,
    receiptItems: receiptItems ?? this.receiptItems,
    taxAndServiceAmount: taxAndServiceAmount ?? this.taxAndServiceAmount,
    isGift: isGift,
    transactionIdByPayer: transactionIdByPayer ?? this.transactionIdByPayer,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
    deletedAt: deletedAt ?? this.deletedAt,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'date': date.toIso8601String(),
    'category': category.name,
    'payers': payers.map((item) => item.toJson()).toList(),
    'shares': shares.map((item) => item.toJson()).toList(),
    'splitType': splitType.name,
    'receiptItems': receiptItems.map((item) => item.toJson()).toList(),
    'taxAndServiceAmount': taxAndServiceAmount,
    'isGift': isGift,
    'transactionIdByPayer': transactionIdByPayer,
    'createdBy': createdBy,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
    'deletedAt': deletedAt?.toIso8601String(),
  };

  factory SpaceExpense.fromJson(Map<String, dynamic> json) => SpaceExpense(
    id: json['id'] as String,
    title: json['title'] as String,
    amount: (json['amount'] as num).toDouble(),
    date: DateTime.parse(json['date'] as String),
    category: ExpenseCategory.values.byName(json['category'] as String? ?? 'other'),
    payers: (json['payers'] as List<dynamic>? ?? const []).map((item) => ExpensePayer.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    shares: (json['shares'] as List<dynamic>? ?? const []).map((item) => ExpenseShare.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    splitType: SplitType.values.byName(json['splitType'] as String? ?? 'equal'),
    receiptItems: (json['receiptItems'] as List<dynamic>? ?? const []).map((item) => ReceiptSplitItem.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    taxAndServiceAmount: (json['taxAndServiceAmount'] as num? ?? 0).toDouble(),
    isGift: json['isGift'] as bool? ?? false,
    transactionIdByPayer: (json['transactionIdByPayer'] as Map<String, dynamic>? ?? const {}).map((key, value) => MapEntry(key, value as String)),
    createdBy: json['createdBy'] as String?,
    createdAt: json['createdAt'] == null ? null : DateTime.tryParse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] == null ? null : DateTime.tryParse(json['updatedAt'] as String),
    deletedAt: json['deletedAt'] == null ? null : DateTime.tryParse(json['deletedAt'] as String),
  );
}

enum PotEntryType { deposit, withdrawal }

/// حركة صندوق مشترك واحدة (راجع S10) — إيداع مساهمة أو سحب مصروف.
/// السحب يُنشئ مصروف «هدية» ضمنياً (بلا ذمّة فردية، الكل ساهم أصلاً).
class PotEntry {
  const PotEntry({required this.id, required this.memberId, required this.type, required this.amount, this.note = '', this.date, this.transactionId});
  final String id;
  final String memberId;
  final PotEntryType type;
  final double amount;
  final String note;
  final DateTime? date;
  final String? transactionId;

  double get signedAmount => type == PotEntryType.deposit ? amount : -amount;

  Map<String, dynamic> toJson() => {'id': id, 'memberId': memberId, 'type': type.name, 'amount': amount, 'note': note, 'date': date?.toIso8601String(), 'transactionId': transactionId};
  factory PotEntry.fromJson(Map<String, dynamic> json) => PotEntry(id: json['id'] as String, memberId: json['memberId'] as String, type: PotEntryType.values.byName(json['type'] as String), amount: (json['amount'] as num).toDouble(), note: json['note'] as String? ?? '', date: json['date'] == null ? null : DateTime.tryParse(json['date'] as String), transactionId: json['transactionId'] as String?);
}

enum RecurringBillAmountKind { fixed, variable }

/// فاتورة سكن متكرّرة (راجع S9) — [linkedRentContractId] يربطها بعقد
/// إيجار حقيقي من ميزة الإيجارات لو المساحة سكن مشترك ودفعة الإيجار
/// نفسها مسجّلة هناك، بدل ازدواج التسجيل.
class RecurringBill {
  const RecurringBill({required this.id, required this.name, required this.amountKind, this.fixedAmount, required this.dueDay, this.payerMemberId, this.category = ExpenseCategory.utilities, this.linkedRentContractId, this.active = true});
  final String id;
  final String name;
  final RecurringBillAmountKind amountKind;
  final double? fixedAmount;
  final int dueDay;
  final String? payerMemberId;
  final ExpenseCategory category;
  final String? linkedRentContractId;
  final bool active;

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'amountKind': amountKind.name, 'fixedAmount': fixedAmount, 'dueDay': dueDay, 'payerMemberId': payerMemberId, 'category': category.name, 'linkedRentContractId': linkedRentContractId, 'active': active};
  factory RecurringBill.fromJson(Map<String, dynamic> json) => RecurringBill(id: json['id'] as String, name: json['name'] as String, amountKind: RecurringBillAmountKind.values.byName(json['amountKind'] as String), fixedAmount: (json['fixedAmount'] as num?)?.toDouble(), dueDay: json['dueDay'] as int, payerMemberId: json['payerMemberId'] as String?, category: ExpenseCategory.values.byName(json['category'] as String? ?? 'utilities'), linkedRentContractId: json['linkedRentContractId'] as String?, active: json['active'] as bool? ?? true);
}

enum SettlementStatus { pending, remindedAt, confirmed }

/// تحويل واحد ضمن خطة التسوية المبسّطة (S8) — [fromMemberId] يدفع
/// لـ[toMemberId]. يُشتق دائماً من [simplifyDebts]، لا يُخزَّن كخطة
/// ثابتة؛ ما يُخزَّن فعلياً هو [SettlementRecord] بعد التأكيد.
class SettlementTransfer {
  const SettlementTransfer({required this.fromMemberId, required this.toMemberId, required this.amount});
  final String fromMemberId;
  final String toMemberId;
  final double amount;
}

/// تسوية مؤكَّدة فعلياً — الفرق بين خطة [SettlementTransfer] المقترحة
/// (تُحسب دائماً، لا تُخزَّن) وسجل حقيقي بتاريخ ودليل.
class SettlementRecord {
  const SettlementRecord({required this.id, required this.fromMemberId, required this.toMemberId, required this.amount, this.method, this.note = '', this.confirmedAt, this.transactionId});
  final String id;
  final String fromMemberId;
  final String toMemberId;
  final double amount;
  final String? method;
  final String note;
  final DateTime? confirmedAt;

  /// معرّف حركة «المال» عند المستلم (دخل) — الدافع لا حركة له، نفس
  /// مبدأ الدَّين العادي: التسديد يُسجَّل عند من استلم فقط.
  final String? transactionId;

  Map<String, dynamic> toJson() => {'id': id, 'fromMemberId': fromMemberId, 'toMemberId': toMemberId, 'amount': amount, 'method': method, 'note': note, 'confirmedAt': confirmedAt?.toIso8601String(), 'transactionId': transactionId};
  factory SettlementRecord.fromJson(Map<String, dynamic> json) => SettlementRecord(id: json['id'] as String, fromMemberId: json['fromMemberId'] as String, toMemberId: json['toMemberId'] as String, amount: (json['amount'] as num).toDouble(), method: json['method'] as String?, note: json['note'] as String? ?? '', confirmedAt: json['confirmedAt'] == null ? null : DateTime.tryParse(json['confirmedAt'] as String), transactionId: json['transactionId'] as String?);
}

IconData spaceKindIcon(SpaceKind kind) => switch (kind) {
  SpaceKind.trip => Icons.flight_rounded,
  SpaceKind.flat => Icons.home_rounded,
  SpaceKind.family => Icons.family_restroom_rounded,
  SpaceKind.friends => Icons.groups_rounded,
  SpaceKind.project => Icons.handshake_rounded,
  SpaceKind.other => Icons.more_horiz_rounded,
};

/// مساحة واحدة — الحاوية الكاملة لعضو ومصاريف وصندوق وفواتير وتسويات.
class Space {
  const Space({
    required this.id,
    required this.name,
    required this.kind,
    required this.mode,
    required this.members,
    this.expenses = const [],
    this.potEntries = const [],
    this.recurringBills = const [],
    this.settlements = const [],
    this.startDate,
    this.endDate,
    this.budget,
    this.accountId,
    this.sharedSpaceId,
    this.archived = false,
    this.createdBy,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String name;
  final SpaceKind kind;
  final SpaceMode mode;
  final List<SpaceMember> members;
  final List<SpaceExpense> expenses;
  final List<PotEntry> potEntries;
  final List<RecurringBill> recurringBills;
  final List<SettlementRecord> settlements;

  /// مدة اختيارية (رحلة عادةً) — `null` لمساحة بلا مدة محدَّدة (سكن، عائلة).
  final DateTime? startDate;
  final DateTime? endDate;
  final double? budget;

  /// الحساب الافتراضي بـ«المال» اللي تنسجّل عليه المعاملات الناتجة.
  final String? accountId;

  /// معرّف المساحة على الخادم لو مربوطة فعلياً بأعضاء آخرين حقيقيين.
  /// مساحة محلية بحتة (كل الأعضاء وهميون بلا `userId`) تبقى `null`.
  final String? sharedSpaceId;
  final bool archived;
  final String? createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  bool get isPot => mode == SpaceMode.sharedPot;
  bool get isShared => sharedSpaceId != null;

  List<SpaceExpense> get activeExpenses => expenses.where((item) => item.deletedAt == null).toList();
  List<SpaceMember> get activeMembers => members.where((item) => item.isActive).toList();

  SpaceMember? memberById(String id) => members.where((item) => item.id == id).firstOrNull;

  /// رصيد الصندوق الحالي — مجموع كل الحركات الموقَّعة.
  double get potBalance => potEntries.fold(0, (sum, item) => sum + item.signedAmount);
  double potSpentInMonth(DateTime month) => potEntries.where((item) => item.type == PotEntryType.withdrawal && item.date != null && item.date!.year == month.year && item.date!.month == month.month).fold(0, (sum, item) => sum + item.amount);
  double memberContributionInMonth(String memberId, DateTime month) => potEntries.where((item) => item.memberId == memberId && item.type == PotEntryType.deposit && item.date != null && item.date!.year == month.year && item.date!.month == month.month).fold(0, (sum, item) => sum + item.amount);

  /// إجمالي المصاريف (بلا الهدايا — ما لها أثر على الذمم أصلاً، لكنها
  /// تُحسب بالإجمالي المالي الكلي للمساحة نفسها).
  double get totalSpent => activeExpenses.fold(0, (sum, item) => sum + item.amount);

  /// صافي رصيد كل عضو داخل المساحة قبل أي تسوية مؤكَّدة — موجب له،
  /// سالب عليه. يشمل أثر التسويات المؤكَّدة فعلاً (`settlements`).
  Map<String, double> get netBalances {
    final balances = <String, double>{for (final member in activeMembers) member.id: 0};
    for (final expense in activeExpenses) {
      // الهدية مصروف حقيقي (يُحسب بـ`totalSpent`/الإحصائيات) لكن بلا
      // ذمّة على أحد — لا يلمس الأرصدة إطلاقاً، لا كدفعة ولا كحصّة.
      if (expense.isGift) continue;
      for (final payer in expense.payers) {
        balances[payer.memberId] = (balances[payer.memberId] ?? 0) + payer.amount;
      }
      for (final share in expense.shares) {
        balances[share.memberId] = (balances[share.memberId] ?? 0) - share.amount;
      }
    }
    for (final settlement in settlements) {
      balances[settlement.fromMemberId] = (balances[settlement.fromMemberId] ?? 0) + settlement.amount;
      balances[settlement.toMemberId] = (balances[settlement.toMemberId] ?? 0) - settlement.amount;
    }
    return balances;
  }

  double netBalanceOf(String memberId) => netBalances[memberId] ?? 0;

  /// خطة التسوية المبسّطة الحالية — تُحسب دائماً من [netBalances]، لا
  /// تُخزَّن (راجع [simplifyDebts]).
  List<SettlementTransfer> get settlementPlan => simplifyDebts(netBalances);

  /// من دفع أكثر من الجميع (راجع S11 «الأكثر دفعاً»).
  SpaceMember? get topPayer {
    final totals = <String, double>{};
    for (final expense in activeExpenses) {
      for (final payer in expense.payers) {
        totals[payer.memberId] = (totals[payer.memberId] ?? 0) + payer.amount;
      }
    }
    if (totals.isEmpty) return null;
    final topId = totals.entries.reduce((a, b) => a.value >= b.value ? a : b).key;
    return memberById(topId);
  }

  /// أغلى يوم إنفاقاً (راجع S11 «أغلى يوم»).
  ({DateTime day, double amount})? get mostExpensiveDay {
    final totals = <DateTime, double>{};
    for (final expense in activeExpenses) {
      final day = DateTime(expense.date.year, expense.date.month, expense.date.day);
      totals[day] = (totals[day] ?? 0) + expense.amount;
    }
    if (totals.isEmpty) return null;
    final entry = totals.entries.reduce((a, b) => a.value >= b.value ? a : b);
    return (day: entry.key, amount: entry.value);
  }

  Map<ExpenseCategory, double> get spendByCategory {
    final totals = <ExpenseCategory, double>{};
    for (final expense in activeExpenses) {
      totals[expense.category] = (totals[expense.category] ?? 0) + expense.amount;
    }
    return totals;
  }

  bool get isFullySettled => netBalances.values.every((value) => value.abs() < 0.01);

  Space copyWith({String? name, SpaceKind? kind, SpaceMode? mode, List<SpaceMember>? members, List<SpaceExpense>? expenses, List<PotEntry>? potEntries, List<RecurringBill>? recurringBills, List<SettlementRecord>? settlements, DateTime? startDate, DateTime? endDate, double? budget, bool clearBudget = false, String? accountId, String? sharedSpaceId, bool clearSharedSpace = false, bool? archived}) => Space(
    id: id,
    name: name ?? this.name,
    kind: kind ?? this.kind,
    mode: mode ?? this.mode,
    members: members ?? this.members,
    expenses: expenses ?? this.expenses,
    potEntries: potEntries ?? this.potEntries,
    recurringBills: recurringBills ?? this.recurringBills,
    settlements: settlements ?? this.settlements,
    startDate: startDate ?? this.startDate,
    endDate: endDate ?? this.endDate,
    budget: clearBudget ? null : (budget ?? this.budget),
    accountId: accountId ?? this.accountId,
    sharedSpaceId: clearSharedSpace ? null : (sharedSpaceId ?? this.sharedSpaceId),
    archived: archived ?? this.archived,
    createdBy: createdBy,
    createdAt: createdAt,
    updatedAt: DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'kind': kind.name,
    'mode': mode.name,
    'members': members.map((item) => item.toJson()).toList(),
    'expenses': expenses.map((item) => item.toJson()).toList(),
    'potEntries': potEntries.map((item) => item.toJson()).toList(),
    'recurringBills': recurringBills.map((item) => item.toJson()).toList(),
    'settlements': settlements.map((item) => item.toJson()).toList(),
    'startDate': startDate?.toIso8601String(),
    'endDate': endDate?.toIso8601String(),
    'budget': budget,
    'accountId': accountId,
    'sharedSpaceId': sharedSpaceId,
    'archived': archived,
    'createdBy': createdBy,
    'createdAt': createdAt?.toIso8601String(),
    'updatedAt': updatedAt?.toIso8601String(),
  };

  factory Space.fromJson(Map<String, dynamic> json) => Space(
    id: json['id'] as String,
    name: json['name'] as String,
    kind: SpaceKind.values.byName(json['kind'] as String? ?? 'other'),
    mode: SpaceMode.values.byName(json['mode'] as String? ?? 'splitAndSettle'),
    members: (json['members'] as List<dynamic>? ?? const []).map((item) => SpaceMember.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    expenses: (json['expenses'] as List<dynamic>? ?? const []).map((item) => SpaceExpense.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    potEntries: (json['potEntries'] as List<dynamic>? ?? const []).map((item) => PotEntry.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    recurringBills: (json['recurringBills'] as List<dynamic>? ?? const []).map((item) => RecurringBill.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    settlements: (json['settlements'] as List<dynamic>? ?? const []).map((item) => SettlementRecord.fromJson(Map<String, dynamic>.from(item as Map))).toList(),
    startDate: json['startDate'] == null ? null : DateTime.tryParse(json['startDate'] as String),
    endDate: json['endDate'] == null ? null : DateTime.tryParse(json['endDate'] as String),
    budget: (json['budget'] as num?)?.toDouble(),
    accountId: json['accountId'] as String?,
    sharedSpaceId: json['sharedSpaceId'] as String?,
    archived: json['archived'] as bool? ?? false,
    createdBy: json['createdBy'] as String?,
    createdAt: json['createdAt'] == null ? null : DateTime.tryParse(json['createdAt'] as String),
    updatedAt: json['updatedAt'] == null ? null : DateTime.tryParse(json['updatedAt'] as String),
  );
}

/// خوارزمية تبسيط الديون — القلب الحسابي للتسوية المبسّطة (S8).
///
/// بتاخد أرصدة صافية (موجب = له، سالب = عليه) وترجّع أقل عدد تحويلات
/// ممكن يُسوّي الكل. **مش بالضرورة الأمثل رياضياً** (المشكلة الكاملة
/// NP-hard لعدد كبير من الأعضاء) — خوارزمية جشعة (greedy): بكل خطوة
/// توصل أكبر دائن بأكبر مدين بأصغر مبلغ بينهم، وتكرر. هاي أفضل توازن
/// عملي بين بساطة الكود وجودة النتيجة لمجموعات صغيرة (2–15 عضو، الحجم
/// الواقعي لأي مساحة). مثال: 3 تحويلات بدل 9 (راجع نص S8 بالتصميم).
List<SettlementTransfer> simplifyDebts(Map<String, double> netBalances) {
  final creditors = <MapEntry<String, double>>[];
  final debtors = <MapEntry<String, double>>[];
  for (final entry in netBalances.entries) {
    if (entry.value > 0.01) {
      creditors.add(entry);
    } else if (entry.value < -0.01) {
      debtors.add(MapEntry(entry.key, -entry.value));
    }
  }
  creditors.sort((a, b) => b.value.compareTo(a.value));
  debtors.sort((a, b) => b.value.compareTo(a.value));

  final transfers = <SettlementTransfer>[];
  var ci = 0, di = 0;
  var creditorsList = creditors.map((entry) => MapEntry(entry.key, entry.value)).toList();
  var debtorsList = debtors.map((entry) => MapEntry(entry.key, entry.value)).toList();
  while (ci < creditorsList.length && di < debtorsList.length) {
    final creditor = creditorsList[ci];
    final debtor = debtorsList[di];
    final amount = creditor.value < debtor.value ? creditor.value : debtor.value;
    final rounded = (amount * 100).round() / 100;
    if (rounded > 0.01) {
      transfers.add(SettlementTransfer(fromMemberId: debtor.key, toMemberId: creditor.key, amount: rounded));
    }
    creditorsList[ci] = MapEntry(creditor.key, creditor.value - amount);
    debtorsList[di] = MapEntry(debtor.key, debtor.value - amount);
    if (creditorsList[ci].value <= 0.01) ci++;
    if (debtorsList[di].value <= 0.01) di++;
  }
  return transfers;
}

/// يقسم [amount] على [count] بالتساوي، ويعوّض فرق التقريب (سنتات) على
/// أول الحصص — بلا هالتعويض بيصير مجموع الحصص أقل من المبلغ الأصلي
/// بفلس أو فلسين (0.10 / 3 = 0.03333...).
List<double> splitEqually(double amount, int count) {
  if (count <= 0) return const [];
  final cents = (amount * 100).round();
  final base = cents ~/ count;
  final remainder = cents % count;
  return List.generate(count, (index) => (base + (index < remainder ? 1 : 0)) / 100);
}

/// يقسم [amount] على [shares] (خارطة عضو ← عدد حصص) بنسبة الحصص —
/// نفس منطق تعويض التقريب أعلاه، موزَّع حسب الوزن لا بالتساوي.
Map<String, double> splitByShares(double amount, Map<String, int> shares) {
  final totalShares = shares.values.fold(0, (sum, item) => sum + item);
  if (totalShares <= 0) return {};
  final cents = (amount * 100).round();
  final entries = shares.entries.toList();
  var allocated = 0;
  final result = <String, int>{};
  for (final entry in entries) {
    final share = (cents * entry.value / totalShares).floor();
    result[entry.key] = share;
    allocated += share;
  }
  var remainder = cents - allocated;
  var index = 0;
  while (remainder > 0 && entries.isNotEmpty) {
    final key = entries[index % entries.length].key;
    result[key] = (result[key] ?? 0) + 1;
    remainder--;
    index++;
  }
  return result.map((key, value) => MapEntry(key, value / 100));
}
