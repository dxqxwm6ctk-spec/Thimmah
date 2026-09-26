/// المساحة المشتركة على الخادم — نسخة الشروط والعضوية المتّفق عليها
/// بين كل الأعضاء الحقيقيين. كل عضو يحتفظ بنسخته المحلية الكاملة
/// (`Space`) اللي تتزامن من هون؛ الخادم ما يعرف شي عن حسابات أي عضو
/// أو مصاريفه الشخصية الأخرى — فقط ما يخص هالمساحة.
enum SharedSpaceMemberStatus { invited, active, left }

class SharedSpace {
  const SharedSpace({
    required this.id,
    required this.createdByUserId,
    required this.name,
    required this.kind,
    required this.mode,
    this.startDate,
    this.endDate,
    this.budget,
    this.currency = 'JOD',
    this.archived = false,
    this.inviteCode,
    this.inviteExpiresAt,
    this.createdAt,
  });

  final String id;
  final String createdByUserId;
  final String name;
  final String kind;
  final String mode;
  final DateTime? startDate;
  final DateTime? endDate;
  final double? budget;
  final String currency;
  final bool archived;
  final String? inviteCode;
  final DateTime? inviteExpiresAt;
  final DateTime? createdAt;

  factory SharedSpace.fromRow(Map<String, dynamic> row) => SharedSpace(
    id: row['id'] as String,
    createdByUserId: row['created_by_user_id'] as String,
    name: row['name'] as String,
    kind: row['kind'] as String? ?? 'other',
    mode: row['mode'] as String? ?? 'splitAndSettle',
    startDate: _date(row['start_date']),
    endDate: _date(row['end_date']),
    budget: (row['budget'] as num?)?.toDouble(),
    currency: row['currency'] as String? ?? 'JOD',
    archived: row['archived'] as bool? ?? false,
    inviteCode: row['invite_code'] as String?,
    inviteExpiresAt: _date(row['invite_expires_at']),
    createdAt: _date(row['created_at']),
  );
}

/// معاينة دعوة قبل الانضمام — يراها الشخص الفاعل يدخل الرمز قبل ما
/// يصير عضواً فعلياً، بحقول محدودة (لا مصاريف ولا أرصدة).
class SpaceInvitePreview {
  const SpaceInvitePreview({required this.spaceId, required this.name, required this.kind, required this.mode, required this.memberCount, this.creatorName = '', this.expiresAt});
  final String spaceId;
  final String name;
  final String kind;
  final String mode;
  final int memberCount;
  final String creatorName;
  final DateTime? expiresAt;

  factory SpaceInvitePreview.fromRow(Map<String, dynamic> row) => SpaceInvitePreview(
    spaceId: row['id'] as String,
    name: row['name'] as String,
    kind: row['kind'] as String? ?? 'other',
    mode: row['mode'] as String? ?? 'splitAndSettle',
    memberCount: row['member_count'] as int? ?? 0,
    creatorName: row['creator_name'] as String? ?? '',
    expiresAt: _date(row['invite_expires_at']),
  );
}

class SharedSpaceMember {
  const SharedSpaceMember({required this.id, required this.spaceId, required this.userId, required this.displayName, this.status = SharedSpaceMemberStatus.active, this.isAdmin = false, this.potTargetAmount, this.joinedAt});
  final String id;
  final String spaceId;
  final String userId;
  final String displayName;
  final SharedSpaceMemberStatus status;
  final bool isAdmin;
  final double? potTargetAmount;
  final DateTime? joinedAt;

  factory SharedSpaceMember.fromRow(Map<String, dynamic> row) => SharedSpaceMember(
    id: row['id'] as String,
    spaceId: row['space_id'] as String,
    userId: row['user_id'] as String,
    displayName: row['display_name'] as String? ?? '',
    status: SharedSpaceMemberStatus.values.byName(row['status'] as String? ?? 'active'),
    isAdmin: row['is_admin'] as bool? ?? false,
    potTargetAmount: (row['pot_target_amount'] as num?)?.toDouble(),
    joinedAt: _date(row['joined_at']),
  );
}

/// مصروف مشترك مُزامَن — نفس حقول `SpaceExpense` المحلية، بس الدافعون
/// والحصص بمعرّفات أعضاء الخادم (`shared_space_members.id`) لا معرّفات
/// محلية. `payload` يحمل بنود الفاتورة والضريبة (JSON حر، لا حاجة
/// لأعمدة منفصلة لحقل نادر الاستعمال).
class SharedSpaceExpense {
  const SharedSpaceExpense({required this.id, required this.spaceId, required this.title, required this.amount, required this.date, required this.category, required this.splitType, required this.payers, required this.shares, this.isGift = false, this.createdBy, this.payload = const {}, this.createdAt, this.updatedAt, this.deletedAt});
  final String id;
  final String spaceId;
  final String title;
  final double amount;
  final DateTime date;
  final String category;
  final String splitType;
  final Map<String, double> payers;
  final Map<String, double> shares;
  final bool isGift;
  final String? createdBy;
  final Map<String, dynamic> payload;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;

  factory SharedSpaceExpense.fromRow(Map<String, dynamic> row) => SharedSpaceExpense(
    id: row['id'] as String,
    spaceId: row['space_id'] as String,
    title: row['title'] as String,
    amount: (row['amount'] as num).toDouble(),
    date: DateTime.parse(row['date'] as String),
    category: row['category'] as String? ?? 'other',
    splitType: row['split_type'] as String? ?? 'equal',
    payers: _amountMap(row['payers']),
    shares: _amountMap(row['shares']),
    isGift: row['is_gift'] as bool? ?? false,
    createdBy: row['created_by'] as String?,
    payload: row['payload'] == null ? const {} : Map<String, dynamic>.from(row['payload'] as Map),
    createdAt: _date(row['created_at']),
    updatedAt: _date(row['updated_at']),
    deletedAt: _date(row['deleted_at']),
  );
}

class SharedPotEntry {
  const SharedPotEntry({required this.id, required this.spaceId, required this.memberId, required this.type, required this.amount, this.note = '', this.date, this.createdAt});
  final String id;
  final String spaceId;
  final String memberId;
  final String type;
  final double amount;
  final String note;
  final DateTime? date;
  final DateTime? createdAt;

  factory SharedPotEntry.fromRow(Map<String, dynamic> row) => SharedPotEntry(
    id: row['id'] as String,
    spaceId: row['space_id'] as String,
    memberId: row['member_id'] as String,
    type: row['type'] as String,
    amount: (row['amount'] as num).toDouble(),
    note: row['note'] as String? ?? '',
    date: _date(row['date']),
    createdAt: _date(row['created_at']),
  );
}

class SharedSettlement {
  const SharedSettlement({required this.id, required this.spaceId, required this.fromMemberId, required this.toMemberId, required this.amount, this.method, this.note = '', this.confirmedBy, this.confirmedAt});
  final String id;
  final String spaceId;
  final String fromMemberId;
  final String toMemberId;
  final double amount;
  final String? method;
  final String note;
  final String? confirmedBy;
  final DateTime? confirmedAt;

  factory SharedSettlement.fromRow(Map<String, dynamic> row) => SharedSettlement(
    id: row['id'] as String,
    spaceId: row['space_id'] as String,
    fromMemberId: row['from_member_id'] as String,
    toMemberId: row['to_member_id'] as String,
    amount: (row['amount'] as num).toDouble(),
    method: row['method'] as String?,
    note: row['note'] as String? ?? '',
    confirmedBy: row['confirmed_by'] as String?,
    confirmedAt: _date(row['confirmed_at']),
  );
}

Map<String, double> _amountMap(dynamic value) {
  if (value == null) return const {};
  return Map<String, dynamic>.from(value as Map).map((key, item) => MapEntry(key, (item as num).toDouble()));
}

DateTime? _date(dynamic value) => value == null ? null : DateTime.tryParse(value.toString());
