/// الجمعية: مجموعة بيدفع كل عضو فيها مبلغاً ثابتاً كل دورة، وبكل دورة
/// عضو واحد بيقبض المجموع حسب ترتيب متفق عليه. عدد الدورات = عدد الأعضاء.
///
/// النموذج محلي عند المنظّم/العضو: هو اللي بيسجّل مين دفع ومين قبض.
library;

enum CircleFrequency {
  weekly(7),
  biweekly(14),
  monthly(0);

  const CircleFrequency(this.days);

  /// 0 = شهري (بالتقويم، مش 30 يوم ثابتة).
  final int days;
}

class CircleMember {
  const CircleMember({required this.id, required this.name, this.phone, this.isMe = false, this.personId});
  final String id;
  final String name;
  final String? phone;

  /// العضو هو صاحب الجهاز — دفعاته وقبضه بيظهروا بالتقويم ويتسجّلوا بالمال.
  final bool isMe;

  /// ربط اختياري بشخص من «الناس».
  final String? personId;

  CircleMember copyWith({String? name, String? phone, bool? isMe}) => CircleMember(id: id, name: name ?? this.name, phone: phone ?? this.phone, isMe: isMe ?? this.isMe, personId: personId);

  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'phone': phone, 'isMe': isMe, 'personId': personId};
  factory CircleMember.fromJson(Map<String, dynamic> json) => CircleMember(
    id: json['id'] as String,
    name: json['name'] as String,
    phone: json['phone'] as String?,
    isMe: json['isMe'] as bool? ?? false,
    personId: json['personId'] as String?,
  );
}

class SavingsCircle {
  const SavingsCircle({
    required this.id,
    required this.name,
    required this.contribution,
    required this.frequency,
    required this.startDate,
    required this.members,
    this.paid = const {},
    this.payoutsDone = const {},
    this.note = '',
    this.reminders = true,
    this.createdAt,
    this.sharedId,
    this.sharedVersion = 0,
    this.isOrganizer = true,
  });

  final String id;
  final String name;

  /// مبلغ دفعة العضو الواحد بكل دورة.
  final double contribution;
  final CircleFrequency frequency;
  final DateTime startDate;

  /// بترتيب القبض: العضو رقم i بيقبض بالدورة i.
  final List<CircleMember> members;

  /// مفاتيح «رقم الدورة:معرّف العضو» للدفعات المستلمة.
  final Set<String> paid;

  /// أرقام الدورات اللي انسلّم مبلغها لصاحب الدور.
  final Set<int> payoutsDone;
  final String note;
  final bool reminders;
  final DateTime? createdAt;

  /// معرّف الجمعية على الخادم لو صارت مشتركة (`shared_circles.id`).
  final String? sharedId;

  /// نسخة الصف على الخادم — لكشف التعديل المتزامن عند حفظ المنظّم.
  final int sharedVersion;

  /// المنظّم بيعدّل كل شي؛ العضو بجمعية مشتركة بيعلّم دفعته بس.
  final bool isOrganizer;

  bool get isShared => sharedId != null;
  bool get canEdit => !isShared || isOrganizer;
  bool canTogglePayment(String memberId) => canEdit || (me?.id == memberId);

  int get rounds => members.length;
  double get pot => contribution * members.length;
  CircleMember? get me => members.where((member) => member.isMe).firstOrNull;
  int? get myRound {
    final index = members.indexWhere((member) => member.isMe);
    return index < 0 ? null : index;
  }

  DateTime roundDate(int round) {
    if (frequency == CircleFrequency.monthly) {
      final month = DateTime(startDate.year, startDate.month + round);
      final lastDay = DateTime(month.year, month.month + 1, 0).day;
      return DateTime(month.year, month.month, startDate.day > lastDay ? lastDay : startDate.day);
    }
    return DateTime(startDate.year, startDate.month, startDate.day + frequency.days * round);
  }

  DateTime get endDate => roundDate(rounds - 1);

  static String paymentKey(int round, String memberId) => '$round:$memberId';
  bool isPaid(int round, String memberId) => paid.contains(paymentKey(round, memberId));
  int paidCount(int round) => members.where((member) => isPaid(round, member.id)).length;
  bool isRoundComplete(int round) => payoutsDone.contains(round);
  bool get isFinished => rounds > 0 && List.generate(rounds, (round) => round).every(isRoundComplete);

  /// الدورة الحالية: أول دورة ما خلصت (ما انسلّم مبلغها).
  int get currentRound {
    for (var round = 0; round < rounds; round++) {
      if (!isRoundComplete(round)) return round;
    }
    return rounds - 1;
  }

  SavingsCircle copyWith({String? name, double? contribution, CircleFrequency? frequency, DateTime? startDate, List<CircleMember>? members, Set<String>? paid, Set<int>? payoutsDone, String? note, bool? reminders, String? sharedId, bool clearShared = false, int? sharedVersion, bool? isOrganizer}) => SavingsCircle(
    id: id,
    name: name ?? this.name,
    contribution: contribution ?? this.contribution,
    frequency: frequency ?? this.frequency,
    startDate: startDate ?? this.startDate,
    members: members ?? this.members,
    paid: paid ?? this.paid,
    payoutsDone: payoutsDone ?? this.payoutsDone,
    note: note ?? this.note,
    reminders: reminders ?? this.reminders,
    createdAt: createdAt,
    sharedId: clearShared ? null : (sharedId ?? this.sharedId),
    sharedVersion: sharedVersion ?? this.sharedVersion,
    isOrganizer: isOrganizer ?? this.isOrganizer,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'contribution': contribution,
    'frequency': frequency.name,
    'startDate': startDate.toIso8601String(),
    'members': [for (final member in members) member.toJson()],
    'paid': paid.toList(),
    'payoutsDone': payoutsDone.toList(),
    'note': note,
    'reminders': reminders,
    'createdAt': createdAt?.toIso8601String(),
    'sharedId': sharedId,
    'sharedVersion': sharedVersion,
    'isOrganizer': isOrganizer,
  };

  /// اللي بينرفع للخادم: بدون حقول المشاركة المحلية وبدون «أنا» (كل جهاز
  /// بيعرف خانته من عضويته، مش من البيانات المشتركة) وبدون التذكيرات.
  Map<String, dynamic> toSharedPayload() {
    final json = toJson()
      ..remove('sharedId')
      ..remove('sharedVersion')
      ..remove('isOrganizer')
      ..remove('reminders');
    json['members'] = [for (final member in members) (member.copyWith(isMe: false).toJson()..remove('isMe')..remove('personId'))];
    return json;
  }

  /// يبني الجمعية من صف الخادم كما يراها هالمستخدم. [local] النسخة
  /// المحلية (لو موجودة) — منها التذكيرات وربط «الناس».
  factory SavingsCircle.fromShared({required String sharedId, required Map<String, dynamic> payload, required int version, required String? myMemberId, required bool isOrganizer, SavingsCircle? local}) {
    final base = SavingsCircle.fromJson({...payload, 'reminders': local?.reminders ?? true});
    final localPeople = {for (final member in local?.members ?? const <CircleMember>[]) member.id: member.personId};
    return base.copyWith(
      members: [for (final member in base.members) CircleMember(id: member.id, name: member.name, phone: member.phone, isMe: member.id == myMemberId, personId: localPeople[member.id])],
      sharedId: sharedId,
      sharedVersion: version,
      isOrganizer: isOrganizer,
    );
  }

  factory SavingsCircle.fromJson(Map<String, dynamic> json) => SavingsCircle(
    id: json['id'] as String,
    name: json['name'] as String,
    contribution: (json['contribution'] as num).toDouble(),
    frequency: CircleFrequency.values.asNameMap()[json['frequency']] ?? CircleFrequency.monthly,
    startDate: DateTime.parse(json['startDate'] as String),
    members: [for (final member in (json['members'] as List? ?? const [])) CircleMember.fromJson(Map<String, dynamic>.from(member as Map))],
    paid: {for (final key in (json['paid'] as List? ?? const [])) key as String},
    payoutsDone: {for (final round in (json['payoutsDone'] as List? ?? const [])) (round as num).toInt()},
    note: json['note'] as String? ?? '',
    reminders: json['reminders'] as bool? ?? true,
    createdAt: json['createdAt'] == null ? null : DateTime.tryParse(json['createdAt'] as String),
    sharedId: json['sharedId'] as String?,
    sharedVersion: (json['sharedVersion'] as num?)?.toInt() ?? 0,
    isOrganizer: json['isOrganizer'] as bool? ?? true,
  );
}

/// نص ملخّص الجمعية للمشاركة مع الأعضاء (واتساب وغيره).
String circleShareText(SavingsCircle circle, {required String Function(DateTime) formatDate, required String Function(double) formatMoney}) {
  final buffer = StringBuffer()
    ..writeln('جمعية «${circle.name}»')
    ..writeln('الدفعة: ${formatMoney(circle.contribution)} — المبلغ لكل دور: ${formatMoney(circle.pot)}')
    ..writeln('')
    ..writeln('ترتيب القبض:');
  for (var round = 0; round < circle.rounds; round++) {
    final member = circle.members[round];
    final mark = circle.isRoundComplete(round) ? '✅' : (round == circle.currentRound ? '⏳' : '▫️');
    buffer.writeln('$mark ${round + 1}. ${member.name} — ${formatDate(circle.roundDate(round))}');
  }
  final current = circle.currentRound;
  if (!circle.isFinished) {
    final unpaid = circle.members.where((member) => !circle.isPaid(current, member.id)).map((member) => member.name).toList();
    buffer
      ..writeln('')
      ..writeln('الدور الحالي (${current + 1}): ${circle.members[current].name}')
      ..writeln(unpaid.isEmpty ? 'الكل دفع ✔' : 'لسا ما دفع: ${unpaid.join('، ')}');
  }
  return buffer.toString().trim();
}
