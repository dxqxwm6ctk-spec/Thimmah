/// حالة اشتراك المستخدم.
///
/// الافتراضي دايماً [free]: أي شك، أو خطأ شبكة، أو تعذّر قراءة الحالة —
/// النتيجة مجاني. العكس (افتراض Pro عند الشك) بيعطي وصولاً مجانياً لكل
/// من فشل عنده الاتصال.
enum EntitlementStatus {
  /// ما في اشتراك فعّال.
  free,

  /// اشتراك فعّال.
  pro,

  /// لسا عم نقرأ الحالة — ما بنقرر شي بهالأثناء.
  unknown,
}

class EntitlementState {
  const EntitlementState({
    required this.status,
    this.productId,
    this.expiresAt,
    this.willRenew,
    this.isSandbox = false,
    this.error,
  });

  const EntitlementState.unknown() : this(status: EntitlementStatus.unknown);
  const EntitlementState.free() : this(status: EntitlementStatus.free);

  final EntitlementStatus status;

  /// معرّف المنتج المشترَك فيه (monthly / yearly / lifetime).
  final String? productId;

  /// تاريخ الانتهاء — `null` لمدى الحياة، أو لو المتجر ما بيعطيه (Google).
  final DateTime? expiresAt;

  /// هل بيتجدد تلقائياً؟ `false` يعني ألغى التجديد بس لسا فعّال، و`null`
  /// يعني المتجر ما حكى (StoreKit على الجهاز) — ما منخمّن.
  final bool? willRenew;

  /// اشتراك تجريبي (sandbox) — مفيد لتمييزه أثناء التطوير.
  final bool isSandbox;

  /// رسالة خطأ عند تعذّر القراءة. وجودها **ما بيعني** Pro.
  final String? error;

  /// البوابة الوحيدة اللي تستعملها الميزات.
  ///
  /// ملاحظة أمنية: هذا فحص واجهة فقط. الحماية الحقيقية بـSupabase RLS
  /// وبالتحقق من الخادم — ما بنعتمد على قيمة محلية لحماية شي فعلي.
  bool get isPro => status == EntitlementStatus.pro;

  bool get isLoading => status == EntitlementStatus.unknown;

  /// اشتراك مدى الحياة: لا انتهاء ولا تجديد. اشتراك Google بلا تاريخ
  /// بس حالة تجديده معروفة، فما بينحسب مدى الحياة.
  bool get isLifetime => isPro && expiresAt == null && willRenew == null;

  /// فعّال لكن التجديد ملغي — نعرض تنبيهاً لطيفاً لا حجباً.
  bool get isCancelledButActive => isPro && willRenew == false;

  /// كم يوم باقي؟ `null` لمدى الحياة أو للمجاني.
  int? get daysRemaining {
    if (!isPro || expiresAt == null) return null;
    return expiresAt!.difference(DateTime.now()).inDays;
  }

  EntitlementState copyWith({
    EntitlementStatus? status,
    String? productId,
    DateTime? expiresAt,
    bool? willRenew,
    bool? isSandbox,
    String? error,
    bool clearError = false,
    bool clearExpiry = false,
  }) =>
      EntitlementState(
        status: status ?? this.status,
        productId: productId ?? this.productId,
        expiresAt: clearExpiry ? null : expiresAt ?? this.expiresAt,
        willRenew: willRenew ?? this.willRenew,
        isSandbox: isSandbox ?? this.isSandbox,
        error: clearError ? null : error ?? this.error,
      );

  @override
  String toString() => 'EntitlementState($status, product: $productId, expires: $expiresAt)';
}
