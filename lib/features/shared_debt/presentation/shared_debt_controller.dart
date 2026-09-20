import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/data/identifiers.dart';
import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/supabase/supabase_client.dart';
import '../data/supabase_shared_debt_repository.dart';
import '../domain/shared_debt.dart';
import '../domain/shared_debt_repository.dart';

/// هل الدَّين المشترك متاح بهالجلسة؟
///
/// **لا يوجد تنفيذ محلي لهالميزة عمداً** — دَين مشترك بطبيعته بيانات
/// بين طرفين، فما في معنى لنسخة محلية-فقط منه (بعكس الأشخاص/المالية
/// اللي عندها `LocalPeopleRepository`/`LocalFinanceRepository`).
/// مستخدم فعّل «محلي فقط» بإعدادات المزامنة ببساطة ما بيقدر يستعمل
/// هالميزة لحد ما يرجّع السحابة — هذا سلوك متوقَّع لا نقص.
final sharedDebtAvailableProvider = Provider<bool>((ref) {
  final auth = ref.watch(authControllerProvider);
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  return auth.status == AuthStatus.authenticated && cloudReady;
});

final sharedDebtRepositoryProvider = Provider<SharedDebtRepository?>((ref) {
  if (!ref.watch(sharedDebtAvailableProvider)) return null;
  final auth = ref.watch(authControllerProvider);
  return SupabaseSharedDebtRepository(auth.user!.uid);
});

class SharedDebtState {
  const SharedDebtState({
    this.debts = const [],
    this.invitations = const [],
    this.paymentsByDebtId = const {},
    this.inviterNameByInvitationId = const {},
  });

  final List<SharedDebt> debts;
  final List<SharedDebtInvitation> invitations;
  final Map<String, List<SharedDebtPayment>> paymentsByDebtId;

  /// اسم مُرسِل كل دعوة واردة معلّقة — يُملأ فقط للدعوات اللي
  /// المستخدم الحالي طرفها المدعو (`invitee_user_id`)، مش الصادرة.
  final Map<String, String> inviterNameByInvitationId;

  List<SharedDebtInvitation> get pendingReceivedInvitations =>
      invitations.where((invitation) => invitation.isPending).toList();

  SharedDebtBalance balanceOf(SharedDebt debt) =>
      SharedDebtBalance.compute(debt, paymentsByDebtId[debt.id] ?? const []);

  /// الدَّين المرتبط بدعوة — قد يكون `null` بلحظة عابرة لو `load()`
  /// ما زال جارياً، لكنه موجود دايماً بالنتيجة النهائية بفضل توسيع
  /// RLS (migration 012) اللي يخلّي المدعو يقرأ الدَّين المعلّق نفسه.
  SharedDebt? debtOfInvitation(SharedDebtInvitation invitation) =>
      debts.where((debt) => debt.id == invitation.sharedDebtId).firstOrNull;

  SharedDebtState copyWith({
    List<SharedDebt>? debts,
    List<SharedDebtInvitation>? invitations,
    Map<String, List<SharedDebtPayment>>? paymentsByDebtId,
    Map<String, String>? inviterNameByInvitationId,
  }) =>
      SharedDebtState(
        debts: debts ?? this.debts,
        invitations: invitations ?? this.invitations,
        paymentsByDebtId: paymentsByDebtId ?? this.paymentsByDebtId,
        inviterNameByInvitationId: inviterNameByInvitationId ?? this.inviterNameByInvitationId,
      );
}

final sharedDebtControllerProvider =
    StateNotifierProvider<SharedDebtController, AsyncValue<SharedDebtState>>((ref) {
  return SharedDebtController(ref.watch(sharedDebtRepositoryProvider));
});

class SharedDebtController extends StateNotifier<AsyncValue<SharedDebtState>> {
  SharedDebtController(this.repository) : super(const AsyncLoading()) {
    load();
  }

  final SharedDebtRepository? repository;

  /// حماية سباق التزامن — نفس نمط `PeopleController`/`FinanceController`:
  /// عملية `load()` قديمة ما لازم تكتب فوق نتيجة عملية أحدث بدأت
  /// وخلصت أثناء انتظارها.
  int _generation = 0;

  Future<void> load() async {
    final repo = repository;
    if (repo == null) {
      if (mounted) state = const AsyncData(SharedDebtState());
      return;
    }
    final generation = ++_generation;
    try {
      final debts = await repo.loadSharedDebts();
      final invitations = await repo.loadInvitations();
      final paymentsByDebtId = <String, List<SharedDebtPayment>>{};
      for (final debt in debts) {
        paymentsByDebtId[debt.id] = await repo.loadPayments(debt.id);
      }
      // اسم المُرسِل لكل دعوة واردة معلّقة فقط — الدعوات الصادرة ما
      // إلها معنى هون (المستخدم نفسه هو المُرسِل أصلاً).
      final inviterNameByInvitationId = <String, String>{};
      for (final invitation in invitations.where((item) => item.isPending)) {
        final name = await repo.findInviterName(invitation.inviterUserId);
        if (name != null) inviterNameByInvitationId[invitation.id] = name;
      }
      // `mounted` يحمي من حالة الكونترولر تصرّف (dispose) أثناء كل
      // هالانتظار الطويل (عدة نداءات شبكة متتالية) — كتابة `state`
      // بعدها بترمي "Bad state: used after dispose".
      if (!mounted || generation != _generation) return;
      state = AsyncData(SharedDebtState(
        debts: debts,
        invitations: invitations,
        paymentsByDebtId: paymentsByDebtId,
        inviterNameByInvitationId: inviterNameByInvitationId,
      ));
    } catch (error, stackTrace) {
      if (!mounted || generation != _generation) return;
      reportSyncFailure('SharedDebtController.load', error, stackTrace);
      state = AsyncError(error, stackTrace);
    }
  }

  Future<SharedDebt> createSharedDebt({
    required double originalAmount,
    String currency = 'JOD',
    String description = '',
    String? ownerPersonId,
  }) async {
    final repo = _requireRepository();
    final debt = await repo.createSharedDebt(
      originalAmount: originalAmount,
      currency: currency,
      description: description,
      ownerPersonId: ownerPersonId,
    );
    await load();
    return debt;
  }

  Future<({String uid, String displayName})?> findUserByEmail(String email) =>
      _requireRepository().findUserByEmail(email);

  Future<void> sendInvitation({required String sharedDebtId, required String inviteeUserId}) async {
    await _requireRepository().sendInvitation(sharedDebtId: sharedDebtId, inviteeUserId: inviteeUserId);
    await load();
  }

  Future<void> acceptInvitation(String invitationId) async {
    await _requireRepository().acceptInvitation(invitationId);
    await load();
  }

  Future<void> declineInvitation(String invitationId) async {
    await _requireRepository().declineInvitation(invitationId);
    await load();
  }

  Future<void> cancelInvitation(String invitationId) async {
    await _requireRepository().cancelInvitation(invitationId);
    await load();
  }

  /// [idempotencyKey] يُولَّد هون تلقائياً لو ما انمرّر — المستدعي
  /// يقدر يمرّر مفتاحه الخاص لو بده يعيد محاولة نفس الدفعة بأمان بعد
  /// فشل شبكة (مثلاً زر "أعد المحاولة" يحتفظ بنفس المفتاح).
  Future<void> addPayment({
    required String sharedDebtId,
    required double amount,
    String note = '',
    String? idempotencyKey,
  }) async {
    await _requireRepository().addPayment(
      sharedDebtId: sharedDebtId,
      amount: amount,
      note: note,
      idempotencyKey: idempotencyKey ?? newId(),
    );
    await load();
  }

  Future<void> settle(String sharedDebtId) async {
    await _requireRepository().settle(sharedDebtId);
    await load();
  }

  Future<void> cancel(String sharedDebtId) async {
    await _requireRepository().cancel(sharedDebtId);
    await load();
  }

  SharedDebtRepository _requireRepository() {
    final repo = repository;
    if (repo == null) {
      throw const FormatException('الدَّين المشترك يحتاج تسجيل دخول ومزامنة سحابية فعّالة');
    }
    return repo;
  }
}
