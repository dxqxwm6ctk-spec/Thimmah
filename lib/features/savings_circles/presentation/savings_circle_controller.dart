import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/data/identifiers.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/financial_calendar.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../people/presentation/people_controller.dart' show reminderServiceProvider;
import '../domain/savings_circle.dart';

const savingsCircleCategoryName = 'جمعيات';

final savingsCircleControllerProvider = StateNotifierProvider<SavingsCircleController, List<SavingsCircle>>((ref) {
  return SavingsCircleController(
    preferences: ref.watch(sharedPreferencesProvider),
    reminders: ref.watch(reminderServiceProvider),
    finance: () => ref.read(financeControllerProvider.notifier),
  );
});

/// أحداث الجمعيات للتقويم المالي: دفعاتي بكل دور، ويوم قبضي.
/// لو المستخدم منظّم بس (مش عضو)، بيظهر يوم قبض كل دور.
final savingsCircleCalendarEventsProvider = Provider<List<FinancialEvent>>((ref) {
  final circles = ref.watch(savingsCircleControllerProvider);
  return [
    for (final circle in circles)
      for (var round = 0; round < circle.rounds; round++) ...[
        if (circle.me != null)
          FinancialEvent(
            id: 'circle:${circle.id}:pay:$round',
            kind: FinancialEventKind.savingsCircle,
            title: circle.name,
            subtitle: 'دفعتك · الدور ${round + 1}',
            amount: circle.contribution,
            date: circle.roundDate(round),
            done: circle.isPaid(round, circle.me!.id),
            route: '/circles/${circle.id}',
          ),
        if (circle.me == null || circle.myRound == round)
          FinancialEvent(
            id: 'circle:${circle.id}:payout:$round',
            kind: FinancialEventKind.savingsCircle,
            title: circle.name,
            subtitle: circle.myRound == round ? 'دورك تقبض' : 'يقبض: ${circle.members[round].name}',
            amount: circle.pot,
            date: circle.roundDate(round),
            done: circle.isRoundComplete(round),
            route: '/circles/${circle.id}',
          ),
      ],
  ];
});

class SavingsCircleController extends StateNotifier<List<SavingsCircle>> {
  SavingsCircleController({required this.preferences, required this.reminders, required this.finance}) : super(_load(preferences));

  final SharedPreferences preferences;
  final ReminderService reminders;
  final FinanceController Function() finance;

  static const _key = 'savings_circles.v1';

  static List<SavingsCircle> _load(SharedPreferences preferences) {
    final raw = preferences.getString(_key);
    if (raw == null) return const [];
    try {
      return [for (final item in jsonDecode(raw) as List) SavingsCircle.fromJson(Map<String, dynamic>.from(item as Map))];
    } catch (_) {
      return const [];
    }
  }

  Future<void> _persist(List<SavingsCircle> circles) async {
    state = circles;
    await preferences.setString(_key, jsonEncode([for (final circle in circles) circle.toJson()]));
  }

  SavingsCircle? byId(String id) => state.where((circle) => circle.id == id).firstOrNull;

  Future<String> create({required String name, required double contribution, required CircleFrequency frequency, required DateTime startDate, required List<CircleMember> members, String note = '', bool reminders = true}) async {
    _validate(name, contribution, members);
    final circle = SavingsCircle(id: newId(), name: name.trim(), contribution: contribution, frequency: frequency, startDate: startDate, members: members, note: note.trim(), reminders: reminders, createdAt: DateTime.now());
    await _persist([...state, circle]);
    await _syncReminders(circle);
    return circle.id;
  }

  /// تعديل الإعدادات والأعضاء. الدفعات المسجّلة لأعضاء انحذفوا بتنشال.
  Future<void> update(SavingsCircle circle) async {
    _validate(circle.name, circle.contribution, circle.members);
    final memberIds = circle.members.map((member) => member.id).toSet();
    final cleaned = circle.copyWith(
      paid: circle.paid.where((key) => memberIds.contains(key.split(':').last) && int.parse(key.split(':').first) < circle.rounds).toSet(),
      payoutsDone: circle.payoutsDone.where((round) => round < circle.rounds).toSet(),
    );
    await _cancelReminders(byId(circle.id));
    await _persist([for (final item in state) item.id == circle.id ? cleaned : item]);
    await _syncReminders(cleaned);
  }

  Future<void> delete(String id) async {
    await _cancelReminders(byId(id));
    await _persist(state.where((circle) => circle.id != id).toList());
  }

  Future<void> togglePaid(String circleId, int round, String memberId) async {
    final circle = byId(circleId);
    if (circle == null) return;
    final key = SavingsCircle.paymentKey(round, memberId);
    final paid = {...circle.paid};
    paid.contains(key) ? paid.remove(key) : paid.add(key);
    await _save(circle.copyWith(paid: paid));
  }

  Future<void> setAllPaid(String circleId, int round, bool value) async {
    final circle = byId(circleId);
    if (circle == null) return;
    final keys = circle.members.map((member) => SavingsCircle.paymentKey(round, member.id));
    final paid = {...circle.paid};
    value ? paid.addAll(keys) : paid.removeAll(keys);
    await _save(circle.copyWith(paid: paid));
  }

  Future<void> togglePayout(String circleId, int round) async {
    final circle = byId(circleId);
    if (circle == null) return;
    final done = {...circle.payoutsDone};
    done.contains(round) ? done.remove(round) : done.add(round);
    await _save(circle.copyWith(payoutsDone: done));
  }

  /// يسجّل دفعتي أو قبضي كعملية بالمال تحت تصنيف «جمعيات».
  Future<void> recordInFinance({required SavingsCircle circle, required int round, required bool payout, required String accountId}) async {
    final controller = finance();
    final type = payout ? FinanceTransactionType.income : FinanceTransactionType.expense;
    final categoryId = await controller.ensureCategoryId(name: savingsCircleCategoryName, type: FinanceCategoryType.both);
    await controller.addTransaction(
      amount: payout ? circle.pot : circle.contribution,
      type: type,
      categoryId: categoryId,
      accountId: accountId,
      date: DateTime.now(),
      note: payout ? 'قبض جمعية: ${circle.name}' : 'دفعة جمعية: ${circle.name} (الدور ${round + 1})',
    );
  }

  Future<void> _save(SavingsCircle circle) async {
    await _persist([for (final item in state) item.id == circle.id ? circle : item]);
    await _syncReminders(circle);
  }

  void _validate(String name, double contribution, List<CircleMember> members) {
    if (name.trim().isEmpty) throw const FormatException('اسم الجمعية مطلوب');
    if (contribution <= 0) throw const FormatException('أدخل مبلغ دفعة أكبر من صفر');
    if (members.length < 2) throw const FormatException('الجمعية بدها عضوين على الأقل');
    if (members.where((member) => member.isMe).length > 1) throw const FormatException('عضو واحد بس ممكن يكون «أنا»');
  }

  String _reminderId(SavingsCircle circle, int round, String suffix) => 'circle:${circle.id}:$round:$suffix';

  Future<void> _cancelReminders(SavingsCircle? circle) async {
    if (circle == null) return;
    for (var round = 0; round < circle.rounds + 2; round++) {
      await reminders.cancel(_reminderId(circle, round, 'pay'));
      await reminders.cancel(_reminderId(circle, round, 'payout'));
    }
  }

  /// تذكير صباح يوم كل دفعة ما انعلّمت مدفوعة، وتذكير بيوم قبضي.
  Future<void> _syncReminders(SavingsCircle circle) async {
    try {
      await _cancelReminders(circle);
      if (!circle.reminders) return;
      final me = circle.me;
      for (var round = 0; round < circle.rounds; round++) {
        final date = circle.roundDate(round);
        final at = DateTime(date.year, date.month, date.day, 10);
        if (me != null && !circle.isPaid(round, me.id)) {
          await reminders.schedule(id: _reminderId(circle, round, 'pay'), title: 'دفعة جمعية «${circle.name}»', body: 'اليوم موعد دفعتك (الدور ${round + 1})', at: at);
        }
        if (!circle.isRoundComplete(round)) {
          final mine = circle.myRound == round;
          if (me == null || mine) {
            await reminders.schedule(id: _reminderId(circle, round, 'payout'), title: 'جمعية «${circle.name}»', body: mine ? 'اليوم دورك تقبض الجمعية 🎉' : 'اليوم دور ${circle.members[round].name} يقبض', at: at);
          }
        }
      }
    } catch (_) {
      // التذكيرات تحسين — فشلها ما لازم يوقف حفظ الجمعية.
    }
  }
}
