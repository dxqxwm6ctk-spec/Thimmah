import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/data/identifiers.dart';
import '../../../core/notifications/reminder_service.dart';
import '../../../core/settings/settings_controller.dart';
import '../../../core/supabase/supabase_client.dart';
import '../../../l10n/app_localizations.dart';
import '../../finance/domain/finance_models.dart';
import '../../finance/domain/financial_calendar.dart';
import '../../finance/presentation/finance_controller.dart';
import '../../people/presentation/people_controller.dart' show reminderServiceProvider;
import '../data/shared_circle_repository.dart';
import '../domain/savings_circle.dart';

const savingsCircleCategoryName = 'جمعيات';

/// المشاركة بتتطلّب تسجيل الدخول + Supabase جاهز — نفس شرط المساحات.
final sharedCircleRemoteProvider = Provider<SharedCircleRemote?>((ref) {
  final auth = ref.watch(authControllerProvider);
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  if (auth.status != AuthStatus.authenticated || !cloudReady || auth.user == null) return null;
  return SupabaseSharedCircleRepository(auth.user!.uid);
});

/// ترجمات للنصوص اللي بتنولد بلا BuildContext (التقويم، التذكيرات، الملاحظات).
AppLocalizations _strings(Ref ref) => lookupAppLocalizations(Locale(ref.read(settingsControllerProvider).languageCode));

/// ليش المشاركة مش متاحة — حتى ما نطلب «سجّل دخولك» من مستخدم مسجّل
/// أصلاً بينما السبب الحقيقي إن المزامنة السحابية متوقفة.
enum CircleShareBlock { none, signedOut, cloudOff }

final circleShareBlockProvider = Provider<CircleShareBlock>((ref) {
  if (ref.watch(sharedCircleRemoteProvider) != null) return CircleShareBlock.none;
  final status = ref.watch(authControllerProvider).status;
  // Firebase معطّل (disabled) يعني ما في تسجيل دخول أصلاً — نفس حالة السحابة المتوقفة.
  if (status == AuthStatus.unauthenticated || status == AuthStatus.loading) return CircleShareBlock.signedOut;
  return CircleShareBlock.cloudOff;
});

final savingsCircleControllerProvider = StateNotifierProvider<SavingsCircleController, List<SavingsCircle>>((ref) {
  final auth = ref.watch(authControllerProvider);
  return SavingsCircleController(
    strings: () => _strings(ref),
    preferences: ref.watch(sharedPreferencesProvider),
    reminders: ref.watch(reminderServiceProvider),
    finance: () => ref.read(financeControllerProvider.notifier),
    remote: ref.watch(sharedCircleRemoteProvider),
    displayName: auth.user?.displayName ?? '',
  );
});

/// أحداث الجمعيات للتقويم المالي: دفعاتي بكل دور، ويوم قبضي.
/// لو المستخدم منظّم بس (مش عضو)، بيظهر يوم قبض كل دور.
final savingsCircleCalendarEventsProvider = Provider<List<FinancialEvent>>((ref) {
  final circles = ref.watch(savingsCircleControllerProvider);
  ref.watch(settingsControllerProvider.select((settings) => settings.languageCode));
  final l10n = _strings(ref);
  return [
    for (final circle in circles)
      for (var round = 0; round < circle.rounds; round++) ...[
        if (circle.me != null)
          FinancialEvent(
            id: 'circle:${circle.id}:pay:$round',
            kind: FinancialEventKind.savingsCircle,
            title: circle.name,
            subtitle: l10n.scEventMyPayment(round + 1),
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
            subtitle: circle.myRound == round ? l10n.scEventMyPayout : l10n.scRecipient(circle.members[round].name),
            amount: circle.pot,
            date: circle.roundDate(round),
            done: circle.isRoundComplete(round),
            route: '/circles/${circle.id}',
          ),
      ],
  ];
});

class SavingsCircleController extends StateNotifier<List<SavingsCircle>> with WidgetsBindingObserver {
  SavingsCircleController({required this.preferences, required this.reminders, required this.finance, this.remote, this.displayName = '', AppLocalizations Function()? strings, bool observeLifecycle = true})
    : _strings = strings ?? (() => lookupAppLocalizations(const Locale('ar'))),
      _observing = observeLifecycle && remote != null,
      super(_load(preferences)) {
    if (_observing) WidgetsBinding.instance.addObserver(this);
    if (remote != null) syncRemote().catchError((_) {});
  }

  final SharedPreferences preferences;
  final ReminderService reminders;
  final FinanceController Function() finance;

  /// null = بلا تسجيل دخول/سحابة — الجمعيات محلية بس.
  final SharedCircleRemote? remote;
  final String displayName;
  final AppLocalizations Function() _strings;
  final bool _observing;
  Future<void>? _syncing;

  static const _key = 'savings_circles.v1';

  bool get canShare => remote != null;

  @override
  // `state` محجوز لحالة StateNotifier.
  // ignore: avoid_renaming_method_parameters
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    if (lifecycle == AppLifecycleState.resumed) syncRemote().catchError((_) {});
  }

  @override
  void dispose() {
    if (_observing) WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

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
    if (mounted) state = circles;
    await preferences.setString(_key, jsonEncode([for (final circle in circles) circle.toJson()]));
  }

  SavingsCircle? byId(String id) => state.where((circle) => circle.id == id).firstOrNull;

  // ── المزامنة والمشاركة ──────────────────────────────────────────

  /// يجيب الجمعيات المشتركة من الخادم ويدمجها بالمحلية (الخادم بيكسب).
  /// جمعية مشتركة اختفت من الخادم (انحذفت أو غادرها المستخدم) بتنشال محلياً.
  /// لو فشل التحميل ما بيتغيّر شي محلياً.
  Future<void> syncRemote() => _syncing ??= _syncRemote().whenComplete(() => _syncing = null);

  Future<void> _syncRemote() async {
    final remote = this.remote;
    if (remote == null) return;
    final rows = await remote.loadMine();
    if (!mounted) return;
    final byShared = {for (final row in rows) row.id: row};
    final next = <SavingsCircle>[];
    final seen = <String>{};
    for (final circle in state) {
      final sharedId = circle.sharedId;
      if (sharedId == null) {
        next.add(circle);
        continue;
      }
      final row = byShared[sharedId];
      if (row == null) {
        await _cancelReminders(circle);
        continue;
      }
      seen.add(sharedId);
      next.add(SavingsCircle.fromShared(sharedId: row.id, payload: row.payload, version: row.version, myMemberId: row.myMemberId, isOrganizer: row.isOrganizer, local: circle));
    }
    for (final row in rows.where((row) => !seen.contains(row.id))) {
      next.add(SavingsCircle.fromShared(sharedId: row.id, payload: row.payload, version: row.version, myMemberId: row.myMemberId, isOrganizer: row.isOrganizer));
    }
    await _persist(next);
    for (final circle in next.where((circle) => circle.isShared)) {
      await _syncReminders(circle);
    }
  }

  SharedCircleRemote _remote() => remote ?? (throw const FormatException('المشاركة بتحتاج تسجيل الدخول ومزامنة سحابية فعّالة'));

  /// يحوّل جمعية محلية لمشتركة ويرجّع رمز دعوة (صالح 7 أيام).
  Future<String> share(String circleId) async {
    final remote = _remote();
    var circle = byId(circleId) ?? (throw const FormatException('الجمعية غير موجودة'));
    if (!circle.isShared) {
      final row = await remote.create(circle.toSharedPayload(), myMemberId: circle.me?.id, displayName: displayName);
      circle = circle.copyWith(sharedId: row.id, sharedVersion: row.version, isOrganizer: true);
      await _persist([for (final item in state) item.id == circle.id ? circle : item]);
    }
    if (!circle.isOrganizer) throw const FormatException('رمز الدعوة عند منظّم الجمعية');
    final (code, _) = await remote.refreshInvite(circle.sharedId!);
    return code;
  }

  Future<CircleInvitePreview?> previewInvite(String code) => _remote().previewInvite(code);

  /// ينضم لجمعية كخانة العضو [memberId] ويرجّع معرّفها المحلي.
  Future<String?> acceptInvite(String code, String memberId) async {
    final sharedId = await _remote().acceptInvite(code, memberId: memberId, displayName: displayName);
    await syncRemote();
    return state.where((circle) => circle.sharedId == sharedId).firstOrNull?.id;
  }

  /// حفظ أي تعديل: محلياً، أو على الخادم أولاً لو الجمعية مشتركة.
  Future<void> _commit(SavingsCircle circle) async {
    if (!circle.isShared) return _save(circle);
    if (!circle.isOrganizer) throw const FormatException('التعديل لمنظّم الجمعية فقط');
    try {
      final version = await _remote().save(circle.sharedId!, circle.toSharedPayload(), expectedVersion: circle.sharedVersion);
      await _save(circle.copyWith(sharedVersion: version));
    } on CircleVersionConflict {
      await syncRemote();
      rethrow;
    }
  }

  // ── العمليات ─────────────────────────────────────────────────────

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
    await _commit(cleaned);
  }

  /// المنظّم بيحذف الجمعية للكل؛ العضو بجمعية مشتركة بيغادرها بس.
  Future<void> delete(String id) async {
    final circle = byId(id);
    if (circle?.sharedId != null) {
      circle!.isOrganizer ? await _remote().delete(circle.sharedId!) : await _remote().leave(circle.sharedId!);
    }
    await _cancelReminders(circle);
    await _persist(state.where((item) => item.id != id).toList());
  }

  Future<void> togglePaid(String circleId, int round, String memberId) async {
    final circle = byId(circleId);
    if (circle == null) return;
    final key = SavingsCircle.paymentKey(round, memberId);
    final paid = {...circle.paid};
    final nowPaid = !paid.contains(key);
    nowPaid ? paid.add(key) : paid.remove(key);
    if (circle.isShared && !circle.isOrganizer) {
      // العضو بيعلّم دفعته هو بس — عبر دالة الخادم المخصّصة.
      if (circle.me?.id != memberId) throw const FormatException('فيك تعلّم دفعتك إنت بس');
      final version = await _remote().setMyPayment(circle.sharedId!, round, nowPaid);
      await _save(circle.copyWith(paid: paid, sharedVersion: version));
      return;
    }
    await _commit(circle.copyWith(paid: paid));
  }

  Future<void> setAllPaid(String circleId, int round, bool value) async {
    final circle = byId(circleId);
    if (circle == null) return;
    final keys = circle.members.map((member) => SavingsCircle.paymentKey(round, member.id));
    final paid = {...circle.paid};
    value ? paid.addAll(keys) : paid.removeAll(keys);
    await _commit(circle.copyWith(paid: paid));
  }

  Future<void> togglePayout(String circleId, int round) async {
    final circle = byId(circleId);
    if (circle == null) return;
    final done = {...circle.payoutsDone};
    done.contains(round) ? done.remove(round) : done.add(round);
    await _commit(circle.copyWith(payoutsDone: done));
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
      note: payout ? _strings().scNotePayout(circle.name) : _strings().scNotePayment(circle.name, round + 1),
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
          await reminders.schedule(id: _reminderId(circle, round, 'pay'), title: _strings().scReminderPayTitle(circle.name), body: _strings().scReminderPayBody(round + 1), at: at);
        }
        if (!circle.isRoundComplete(round)) {
          final mine = circle.myRound == round;
          if (me == null || mine) {
            await reminders.schedule(id: _reminderId(circle, round, 'payout'), title: _strings().scReminderPayoutTitle(circle.name), body: mine ? _strings().scReminderMyPayoutBody : _strings().scReminderPayoutBody(circle.members[round].name), at: at);
          }
        }
      }
    } catch (_) {
      // التذكيرات تحسين — فشلها ما لازم يوقف حفظ الجمعية.
    }
  }
}
