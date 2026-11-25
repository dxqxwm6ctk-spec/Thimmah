import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'finance_models.dart';

/// معرّف حتمي (deterministic) لمناسبة تكرار واحدة — نفس (rule.id, date)
/// بينتج نفس المعرّف دايماً. هذا أساس منع التكرار: بدل UUID عشوائي
/// (اللي بيولّد سجلاً جديداً كل مرة نعيد التوليد)، نفس المناسبة نفس
/// المعرّف، فـ"إعادة التوليد" بتتحقق فقط: هل هالمعرّف موجود أصلاً؟
///
/// مبني بـSHA-256 على `ruleId|yyyy-MM-dd` ومصفوف لشكل UUID (v5-مانند:
/// hash-based، مو v4 عشوائي) حتى يوافق عمود `uuid` بقاعدة البيانات.
String occurrenceId(String ruleId, DateTime date) {
  final key = '$ruleId|${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  final hash = sha256.convert(utf8.encode(key)).bytes;
  final bytes = hash.sublist(0, 16);
  bytes[6] = (bytes[6] & 0x0f) | 0x50; // نسخة 5 (hash-based) — تميّزه عن newId() العشوائي (نسخة 4).
  bytes[8] = (bytes[8] & 0x3f) | 0x80; // variant RFC 4122
  final hex = bytes.map((byte) => byte.toRadixString(16).padLeft(2, '0')).join();
  return '${hex.substring(0, 8)}-${hex.substring(8, 12)}-${hex.substring(12, 16)}-${hex.substring(16, 20)}-${hex.substring(20)}';
}

/// المناسبة رقم [index] (0-based) لقاعدة تكرار — تُحسب دايماً من
/// `anchor` الأصلي مباشرة، لا من المناسبة السابقة تراكمياً.
///
/// هذا الفرق جوهري لشهري/سنوي: لو حسبنا تراكمياً (كل مناسبة من اللي
/// قبلها)، قاعدة تبدأ 31 يناير بتنزلق لـ28 فبراير، وبعدها "28 + شهر"
/// بتضل عالقة عند 28 لباقي السنة بدل ما ترجع لـ31 بالشهر اللي فيه 31
/// يوم. بالحساب من `anchor` مباشرة، كل مناسبة تحاول تطابق يوم/شهر
/// `anchor` الأصلي، وبس تنقص لو الشهر أقصر.
DateTime _occurrenceAt(DateTime anchor, Recurrence recurrence, int index) => switch (recurrence) {
  Recurrence.daily => anchor.add(Duration(days: index)),
  Recurrence.weekly => anchor.add(Duration(days: index * 7)),
  Recurrence.monthly => _addMonths(anchor, index),
  Recurrence.yearly => _addYears(anchor, index),
};

DateTime _addMonths(DateTime anchor, int months) {
  final totalMonths = anchor.month - 1 + months;
  final year = anchor.year + totalMonths ~/ 12;
  final month = totalMonths % 12 + 1;
  final lastDayOfMonth = DateTime(year, month + 1, 0).day;
  final day = anchor.day > lastDayOfMonth ? lastDayOfMonth : anchor.day;
  return DateTime(year, month, day);
}

DateTime _addYears(DateTime anchor, int years) {
  final year = anchor.year + years;
  // شباط 29 بسنة غير كبيسة بيرجع 28 — نفس منطق `_addMonths` للشهور القصيرة.
  final lastDayOfMonth = DateTime(year, anchor.month + 1, 0).day;
  final day = anchor.day > lastDayOfMonth ? lastDayOfMonth : anchor.day;
  return DateTime(year, anchor.month, day);
}

/// عدد الخطوات التقريبي (بالنقص أو بالضبط، أبداً بالزيادة) من `anchor`
/// لأقرب مناسبة لا تتجاوز [target] — أساس القفز السريع بلا حلقة لقاعدة
/// قديمة جداً. القيمة المرجَعة مضمون إنها تعطي مناسبة ≤ target، فالحلقة
/// اللي بعدها بتضل تمشي للأمام بخطوات قليلة لتوصل بالضبط لأول مناسبة ≥ from.
int _approximateStepsBefore(DateTime anchor, Recurrence recurrence, DateTime target) {
  if (!target.isAfter(anchor)) return 0;
  return switch (recurrence) {
    Recurrence.daily => target.difference(anchor).inDays,
    Recurrence.weekly => target.difference(anchor).inDays ~/ 7,
    Recurrence.monthly => () {
      final months = (target.year - anchor.year) * 12 + (target.month - anchor.month);
      // شهر واحد للخلف احتياطاً: يوم `anchor` ممكن يكون أكبر من يوم target
      // بنفس الشهر المحسوب، فنرجع خطوة ونخلّي الحلقة تتقدّم بأمان.
      return (months - 1).clamp(0, months);
    }(),
    Recurrence.yearly => () {
      final years = target.year - anchor.year;
      return (years - 1).clamp(0, years);
    }(),
  };
}

/// كل مواعيد الاستحقاق لقاعدة تكرار بين `rule.startDate` و[until] (شامل)،
/// وبعدها `rule.endDate` لو موجود. دالة نقية بحتة — لا قراءة ولا كتابة.
///
/// [from] اختياري: لو انبعت، بنقفز مباشرة لأقرب مناسبة ≥ [from] بلا ما
/// نسرد كل مناسبة بين `startDate` و[from] بالذاكرة. ضروري لقاعدة قديمة
/// بتكرار يومي — بلا هالتخطي، توقّع 90 يوماً لقاعدة عمرها 5 سنين
/// بيبني آلاف التواريخ بس ليرمي أغلبها.
List<DateTime> dueOccurrences(RecurringTransaction rule, {required DateTime until, DateTime? from}) {
  if (!rule.active) return const [];
  final effectiveUntil = rule.endDate != null && rule.endDate!.isBefore(until) ? rule.endDate! : until;
  if (rule.startDate.isAfter(effectiveUntil)) return const [];

  var index = from == null ? 0 : _approximateStepsBefore(rule.startDate, rule.recurrence, from);

  final occurrences = <DateTime>[];
  var current = _occurrenceAt(rule.startDate, rule.recurrence, index);
  while (!current.isAfter(effectiveUntil)) {
    if (from == null || !current.isBefore(from)) occurrences.add(current);
    index += 1;
    current = _occurrenceAt(rule.startDate, rule.recurrence, index);
  }
  return occurrences;
}

/// يحوّل قواعد التكرار النشطة لعمليات فعلية جاهزة للإدراج — يقارن
/// بمعرّفات العمليات الموجودة أصلاً (`existingIds`) ويتجاهل أي مناسبة
/// سبق تجسيدها، فبلا فرق كم مرة تنعاد هالدالة، ما بتتكرر ولا عملية.
///
/// [asOf] هو "اليوم" من منظور الاستدعاء — معامل صريح بدل `DateTime.now()`
/// الداخلية حتى الدالة تبقى قابلة للاختبار الحتمي.
List<FinanceTransaction> materializeDueTransactions({required List<RecurringTransaction> rules, required Set<String> existingIds, required DateTime asOf}) {
  final generated = <FinanceTransaction>[];
  for (final rule in rules) {
    for (final date in dueOccurrences(rule, until: asOf)) {
      final id = occurrenceId(rule.id, date);
      if (existingIds.contains(id)) continue;
      generated.add(FinanceTransaction(id: id, amount: rule.amount, type: rule.type, categoryId: rule.categoryId, accountId: rule.accountId, date: date, note: rule.note, createdAt: DateTime.now()));
    }
  }
  return generated;
}

/// أول مناسبة لقاعدة تكرار بدأت عند [anchor] بتاريخ [from] أو بعده (بدون
/// وقت). مستعمل لعرض «التجديد الجاي» لاشتراك تاريخه المخزّن صار قديم.
DateTime nextOccurrenceOnOrAfter(DateTime anchor, Recurrence recurrence, DateTime from) {
  final start = DateTime(anchor.year, anchor.month, anchor.day);
  final target = DateTime(from.year, from.month, from.day);
  if (!start.isBefore(target)) return start;
  var index = _approximateStepsBefore(start, recurrence, target);
  if (index < 0) index = 0;
  var occurrence = _occurrenceAt(start, recurrence, index);
  while (occurrence.isBefore(target)) {
    occurrence = _occurrenceAt(start, recurrence, ++index);
  }
  return occurrence;
}
