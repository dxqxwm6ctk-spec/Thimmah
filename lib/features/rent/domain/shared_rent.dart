/// العقد المشترك بين مؤجّر ومستأجر (7a) — نسخة واحدة على الخادم يراها
/// الطرفان. كل طرف يحتفظ بنسخته المحلية (`RentContract`) اللي تتزامن
/// من هون؛ الخادم ما بيعرف شي عن حسابات أي طرف ولا عقاراته الأخرى.
enum SharedRentStatus { pending, active, stopped, closed }

enum SharedRentPaymentStatus { reported, confirmed, rejected }

enum RentRequestKind { maintenance, postpone, renewal, deposit, other }

enum RentRequestPriority { normal, urgent }

enum RentRequestStatus { open, inProgress, done, accepted, rejected, countered, disputed }

class SharedRentContract {
  const SharedRentContract({
    required this.id,
    required this.landlordUserId,
    required this.landlordName,
    required this.propertyName,
    required this.monthlyRent,
    required this.startDate,
    required this.endDate,
    required this.dueDay,
    required this.status,
    this.tenantUserId,
    this.tenantName = '',
    this.propertyType = 'apartment',
    this.unit = '',
    this.deposit = 0,
    this.currency = 'JOD',
    this.shareReceipts = true,
    this.shareContractFile = true,
    this.allowPaymentReports = true,
    this.allowRequests = true,
    this.autoSendReceipt = true,
    this.contractFilePath,
    this.correctionNote,
    this.inviteCode,
    this.inviteExpiresAt,
    this.linkedAt,
    this.createdAt,
  });

  final String id;
  final String landlordUserId;
  final String? tenantUserId;
  final String landlordName;
  final String tenantName;
  final String propertyName;
  final String propertyType;
  final String unit;
  final double monthlyRent;
  final String currency;
  final DateTime startDate;
  final DateTime endDate;
  final int dueDay;
  final double deposit;
  final bool shareReceipts;
  final bool shareContractFile;
  final bool allowPaymentReports;
  final bool allowRequests;
  final bool autoSendReceipt;
  final String? contractFilePath;

  /// المستأجر ضغط «المعلومات غير صحيحة» بدل القبول — الدعوة ترجع
  /// للمؤجّر مع هالملاحظة ليصحّح ويعيد الإرسال.
  final String? correctionNote;
  final String? inviteCode;
  final DateTime? inviteExpiresAt;
  final SharedRentStatus status;
  final DateTime? linkedAt;
  final DateTime? createdAt;

  bool isLandlord(String uid) => landlordUserId == uid;
  bool get isLinked => tenantUserId != null && status == SharedRentStatus.active;

  factory SharedRentContract.fromRow(Map<String, dynamic> row) => SharedRentContract(
    id: row['id'] as String,
    landlordUserId: row['landlord_user_id'] as String,
    tenantUserId: row['tenant_user_id'] as String?,
    landlordName: row['landlord_name'] as String? ?? '',
    tenantName: row['tenant_name'] as String? ?? '',
    propertyName: row['property_name'] as String? ?? '',
    propertyType: row['property_type'] as String? ?? 'apartment',
    unit: row['unit'] as String? ?? '',
    monthlyRent: (row['monthly_rent'] as num).toDouble(),
    currency: row['currency'] as String? ?? 'JOD',
    startDate: DateTime.parse(row['start_date'] as String),
    endDate: DateTime.parse(row['end_date'] as String),
    dueDay: row['due_day'] as int? ?? 1,
    deposit: (row['deposit'] as num? ?? 0).toDouble(),
    shareReceipts: row['share_receipts'] as bool? ?? true,
    shareContractFile: row['share_contract_file'] as bool? ?? true,
    allowPaymentReports: row['allow_payment_reports'] as bool? ?? true,
    allowRequests: row['allow_requests'] as bool? ?? true,
    autoSendReceipt: row['auto_send_receipt'] as bool? ?? true,
    contractFilePath: row['contract_file_path'] as String?,
    correctionNote: row['correction_note'] as String?,
    inviteCode: row['invite_code'] as String?,
    inviteExpiresAt: _date(row['invite_expires_at']),
    status: SharedRentStatus.values.byName(row['status'] as String? ?? 'pending'),
    linkedAt: _date(row['linked_at']),
    createdAt: _date(row['created_at']),
  );
}

/// معاينة الدعوة قبل القبول (V2) — المستأجر ما يقدر يقرأ العقد نفسه
/// قبل الربط (RLS)، فالمعاينة تجي من دالة `get_rent_invite` محصورة
/// الحقول.
class RentInvitePreview {
  const RentInvitePreview({required this.contractId, required this.landlordName, required this.propertyName, required this.unit, required this.monthlyRent, required this.startDate, required this.endDate, required this.dueDay, required this.deposit, this.createdAt, this.expiresAt});
  final String contractId;
  final String landlordName;
  final String propertyName;
  final String unit;
  final double monthlyRent;
  final DateTime startDate;
  final DateTime endDate;
  final int dueDay;
  final double deposit;
  final DateTime? createdAt;
  final DateTime? expiresAt;

  factory RentInvitePreview.fromRow(Map<String, dynamic> row) => RentInvitePreview(
    contractId: row['id'] as String,
    landlordName: row['landlord_name'] as String? ?? '',
    propertyName: row['property_name'] as String? ?? '',
    unit: row['unit'] as String? ?? '',
    monthlyRent: (row['monthly_rent'] as num).toDouble(),
    startDate: DateTime.parse(row['start_date'] as String),
    endDate: DateTime.parse(row['end_date'] as String),
    dueDay: row['due_day'] as int? ?? 1,
    deposit: (row['deposit'] as num? ?? 0).toDouble(),
    createdAt: _date(row['created_at']),
    expiresAt: _date(row['invite_expires_at']),
  );
}

class SharedRentPayment {
  const SharedRentPayment({required this.id, required this.contractId, required this.period, required this.amount, required this.reportedBy, required this.status, this.method, this.reference = '', this.proofPath, this.receiptNumber, this.paidAt, this.createdAt, this.confirmedAt});
  final String id;
  final String contractId;
  final DateTime period;
  final double amount;
  final String? method;
  final String reference;
  final String? proofPath;
  final String reportedBy;
  final SharedRentPaymentStatus status;
  final String? receiptNumber;
  final DateTime? paidAt;
  final DateTime? createdAt;
  final DateTime? confirmedAt;

  factory SharedRentPayment.fromRow(Map<String, dynamic> row) => SharedRentPayment(
    id: row['id'] as String,
    contractId: row['contract_id'] as String,
    period: DateTime.parse(row['period'] as String),
    amount: (row['amount'] as num).toDouble(),
    method: row['method'] as String?,
    reference: row['reference'] as String? ?? '',
    proofPath: row['proof_path'] as String?,
    reportedBy: row['reported_by'] as String,
    status: SharedRentPaymentStatus.values.byName(row['status'] as String? ?? 'reported'),
    receiptNumber: row['receipt_number'] as String?,
    paidAt: _date(row['paid_at']),
    createdAt: _date(row['created_at']),
    confirmedAt: _date(row['confirmed_at']),
  );
}

/// خصم واحد من التأمين (V8) — كل بند يحتاج دليل (صورة) أو مرجع بند
/// بالعقد، والمستأجر يقدر يعترض على بند واحد بدل التسوية كاملة.
class DepositDeduction {
  const DepositDeduction({required this.title, required this.amount, this.evidence = ''});
  final String title;
  final double amount;
  final String evidence;
  Map<String, dynamic> toJson() => {'title': title, 'amount': amount, 'evidence': evidence};
  factory DepositDeduction.fromJson(Map<String, dynamic> json) => DepositDeduction(title: json['title'] as String? ?? '', amount: (json['amount'] as num? ?? 0).toDouble(), evidence: json['evidence'] as String? ?? '');
}

class RentRequest {
  const RentRequest({required this.id, required this.contractId, required this.createdBy, required this.kind, required this.status, this.description = '', this.priority = RentRequestPriority.normal, this.payload = const {}, this.reply = '', this.photoPaths = const [], this.createdAt, this.updatedAt, this.respondedAt});
  final String id;
  final String contractId;
  final String createdBy;
  final RentRequestKind kind;
  final String description;
  final RentRequestPriority priority;
  final RentRequestStatus status;
  final Map<String, dynamic> payload;
  final String reply;
  final List<String> photoPaths;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? respondedAt;

  bool get isOpen => status == RentRequestStatus.open || status == RentRequestStatus.inProgress || status == RentRequestStatus.countered || status == RentRequestStatus.disputed;

  // ── حمولة التأجيل ────────────────────────────────────────────────
  DateTime? get postponePeriod => _date(payload['period']);
  DateTime? get postponeFrom => _date(payload['from']);
  DateTime? get postponeTo => _date(payload['to']);

  // ── حمولة التجديد ────────────────────────────────────────────────
  double? get renewalRent => (payload['rent'] as num?)?.toDouble();
  DateTime? get renewalStart => _date(payload['start']);
  int? get renewalMonths => payload['months'] as int?;
  double? get renewalDeposit => (payload['deposit'] as num?)?.toDouble();
  DateTime? get respondBy => _date(payload['respond_by']);
  double? get counterRent => (payload['counter_rent'] as num?)?.toDouble();

  // ── حمولة تسوية التأمين ──────────────────────────────────────────
  List<DepositDeduction> get deductions => (payload['deductions'] as List<dynamic>? ?? const []).map((item) => DepositDeduction.fromJson(Map<String, dynamic>.from(item as Map))).toList();
  double get deductionsTotal => deductions.fold(0, (sum, item) => sum + item.amount);
  int? get disputedIndex => payload['disputed_index'] as int?;

  factory RentRequest.fromRow(Map<String, dynamic> row) => RentRequest(
    id: row['id'] as String,
    contractId: row['contract_id'] as String,
    createdBy: row['created_by'] as String,
    kind: RentRequestKind.values.byName(row['kind'] as String),
    description: row['description'] as String? ?? '',
    priority: RentRequestPriority.values.byName(row['priority'] as String? ?? 'normal'),
    status: _requestStatus(row['status'] as String? ?? 'open'),
    payload: row['payload'] == null ? const {} : Map<String, dynamic>.from(row['payload'] as Map),
    reply: row['reply'] as String? ?? '',
    photoPaths: (row['photo_paths'] as List<dynamic>? ?? const []).map((item) => item.toString()).toList(),
    createdAt: _date(row['created_at']),
    updatedAt: _date(row['updated_at']),
    respondedAt: _date(row['responded_at']),
  );
}

/// أسماء الحالات بقاعدة البيانات snake_case — `in_progress` مش `inProgress`.
RentRequestStatus _requestStatus(String value) => value == 'in_progress' ? RentRequestStatus.inProgress : RentRequestStatus.values.byName(value);

String rentRequestStatusDbName(RentRequestStatus status) => status == RentRequestStatus.inProgress ? 'in_progress' : status.name;

DateTime? _date(dynamic value) => value == null ? null : DateTime.tryParse(value.toString());
