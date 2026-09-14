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

/// معرّف الاستحقاق كما هو معرّف في لوحة RevenueCat.
///
/// لازم يطابق حرفياً الـEntitlement identifier هناك، وإلا بيرجع
/// `customerInfo.entitlements.active` فاضي ومهما اشترى المستخدم بيضل
/// مجاني — وهذا عطل صامت بيصعب تشخيصه.
///
/// ⚠️ هذا **معرّف الاستحقاق** (Entitlements بللوحة)، مش معرّف المنتج
/// ولا الـOffering. المنتجات إلها معرّفات ثانية تماماً
/// (`thimmah_monthly_pro` وغيرها) وما بتنفحص هون أبداً.
const String thimmahEntitlementId = 'thimmah_pro';

class EntitlementState {
  const EntitlementState({
    required this.status,
    this.productId,
    this.expiresAt,
    this.willRenew = false,
    this.isSandbox = false,
    this.error,
  });

  const EntitlementState.unknown() : this(status: EntitlementStatus.unknown);
  const EntitlementState.free() : this(status: EntitlementStatus.free);

  final EntitlementStatus status;

  /// معرّف المنتج المشترَك فيه (monthly / yearly / lifetime).
  final String? productId;

  /// تاريخ الانتهاء — `null` للمنتج مدى الحياة.
  final DateTime? expiresAt;

  /// هل بيتجدد تلقائياً؟ `false` يعني ألغى التجديد بس لسا فعّال.
  final bool willRenew;

  /// اشتراك تجريبي (sandbox) — مفيد لتمييزه أثناء التطوير.
  final bool isSandbox;

  /// رسالة خطأ عند تعذّر القراءة. وجودها **ما بيعني** Pro.
  final String? error;

  /// البوابة الوحيدة اللي تستعملها الميزات.
  ///
  /// ملاحظة أمنية: هذا فحص واجهة فقط. الحماية الحقيقية بقواعد Firestore
  /// وبالتحقق من الخادم — ما بنعتمد على قيمة محلية لحماية شي فعلي.
  bool get isPro => status == EntitlementStatus.pro;

  bool get isLoading => status == EntitlementStatus.unknown;

  /// اشتراك مدى الحياة لا ينتهي.
  bool get isLifetime => status == EntitlementStatus.pro && expiresAt == null;

  /// فعّال لكن التجديد ملغي — نعرض تنبيهاً لطيفاً لا حجباً.
  bool get isCancelledButActive => isPro && !willRenew && expiresAt != null;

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
