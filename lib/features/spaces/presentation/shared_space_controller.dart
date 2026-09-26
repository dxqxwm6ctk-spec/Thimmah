import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/data/identifiers.dart';
import '../../../core/errors/sync_failure_reporter.dart';
import '../../../core/notifications/push_notification_service.dart';
import '../../../core/supabase/supabase_client.dart';
import '../data/supabase_shared_space_repository.dart';
import '../domain/shared_space.dart';
import '../domain/space_models.dart';
import 'space_controller.dart';

/// المشاركة تتطلّب تسجيل الدخول + Supabase جاهز — نفس شرط
/// `sharedRentAvailableProvider`/`sharedDebtAvailableProvider`.
final sharedSpaceAvailableProvider = Provider<bool>((ref) {
  final auth = ref.watch(authControllerProvider);
  final cloudReady = ref.watch(supabaseEnabledProvider) && isSupabaseReady;
  return auth.status == AuthStatus.authenticated && cloudReady;
});

final sharedSpaceRepositoryProvider = Provider<SupabaseSharedSpaceRepository?>((ref) {
  if (!ref.watch(sharedSpaceAvailableProvider)) return null;
  return SupabaseSharedSpaceRepository(ref.watch(authControllerProvider).user!.uid);
});

class SharedSpaceState {
  const SharedSpaceState({this.uid, this.spaces = const [], this.membersBySpace = const {}, this.expensesBySpace = const {}, this.potEntriesBySpace = const {}, this.settlementsBySpace = const {}});
  final String? uid;
  final List<SharedSpace> spaces;
  final Map<String, List<SharedSpaceMember>> membersBySpace;
  final Map<String, List<SharedSpaceExpense>> expensesBySpace;
  final Map<String, List<SharedPotEntry>> potEntriesBySpace;
  final Map<String, List<SharedSettlement>> settlementsBySpace;

  SharedSpace? space(String? id) => id == null ? null : spaces.where((item) => item.id == id).firstOrNull;
  List<SharedSpaceMember> members(String? id) => membersBySpace[id] ?? const [];
  List<SharedSpaceExpense> expenses(String? id) => expensesBySpace[id] ?? const [];
  List<SharedPotEntry> potEntries(String? id) => potEntriesBySpace[id] ?? const [];
  List<SharedSettlement> settlements(String? id) => settlementsBySpace[id] ?? const [];

  SharedSpaceMember? myMembership(String? id) => members(id).where((item) => item.userId == uid).firstOrNull;
  bool isAdmin(String? id) => myMembership(id)?.isAdmin ?? false;
}

final sharedSpaceControllerProvider = StateNotifierProvider<SharedSpaceController, AsyncValue<SharedSpaceState>>((ref) {
  final auth = ref.watch(authControllerProvider);
  final controller = SharedSpaceController(ref, ref.watch(sharedSpaceRepositoryProvider), auth.user?.uid, auth.user?.displayName ?? '');
  final subscription = ref.read(pushNotificationServiceProvider).onForegroundData.where((data) => data['type'] == 'shared_space').listen((_) => controller.load());
  ref.onDispose(subscription.cancel);
  return controller;
});

class SharedSpaceController extends StateNotifier<AsyncValue<SharedSpaceState>> {
  SharedSpaceController(this._ref, this.repository, this.uid, this.displayName) : super(const AsyncLoading()) {
    load();
  }

  final Ref _ref;
  final SupabaseSharedSpaceRepository? repository;
  final String? uid;
  final String displayName;
  int _generation = 0;

  SpaceController get _local => _ref.read(spaceControllerProvider.notifier);
  SharedSpaceState get _state => state.valueOrNull ?? SharedSpaceState(uid: uid);

  Future<void> load() async {
    final repo = repository;
    if (repo == null) {
      if (mounted) state = AsyncData(SharedSpaceState(uid: uid));
      return;
    }
    final generation = ++_generation;
    try {
      final spaces = await repo.loadSpaces();
      final members = <String, List<SharedSpaceMember>>{};
      final expenses = <String, List<SharedSpaceExpense>>{};
      final potEntries = <String, List<SharedPotEntry>>{};
      final settlements = <String, List<SharedSettlement>>{};
      for (final space in spaces) {
        members[space.id] = await repo.loadMembers(space.id);
        expenses[space.id] = await repo.loadExpenses(space.id);
        potEntries[space.id] = await repo.loadPotEntries(space.id);
        settlements[space.id] = await repo.loadSettlements(space.id);
      }
      if (!mounted || generation != _generation) return;
      final next = SharedSpaceState(uid: uid, spaces: spaces, membersBySpace: members, expensesBySpace: expenses, potEntriesBySpace: potEntries, settlementsBySpace: settlements);
      state = AsyncData(next);
      await _syncLocal(next);
    } catch (error, stackTrace) {
      if (!mounted || generation != _generation) return;
      reportSyncFailure('SharedSpaceController.load', error, stackTrace);
      state = AsyncError(error, stackTrace);
    }
  }

  SupabaseSharedSpaceRepository _repo() {
    final repo = repository;
    if (repo == null) throw const FormatException('المشاركة تحتاج تسجيل الدخول ومزامنة سحابية فعّالة');
    return repo;
  }

  // ── الدعوة ──────────────────────────────────────────────────────

  /// يرفع مساحة محلية لتصير مشتركة فعلياً على الخادم — ينشئ المساحة
  /// وعضوية المنشئ، ثم يرجّع رمز دعوة للأعضاء الباقين.
  Future<SharedSpace> shareSpace(Space local) async {
    final repo = _repo();
    final existing = _state.space(local.sharedSpaceId);
    if (existing != null) return refreshInvite(existing.id);
    final created = await repo.createSpace(name: local.name, kind: local.kind.name, mode: local.mode.name, startDate: local.startDate, endDate: local.endDate, budget: local.budget, creatorDisplayName: displayName);
    await _local.linkShared(local.id, created.id);
    await load();
    return refreshInvite(created.id);
  }

  Future<SharedSpace> refreshInvite(String sharedSpaceId) async {
    final shared = await _repo().refreshInvite(sharedSpaceId);
    await load();
    return shared;
  }

  Future<SpaceInvitePreview?> previewInvite(String code) => _repo().previewInvite(code);

  Future<Space?> acceptInvite(String code) async {
    final spaceId = await _repo().acceptInvite(code, displayName);
    await load();
    return _local.bySharedId(spaceId);
  }

  Future<void> leaveSpace(Space local) async {
    final sharedId = local.sharedSpaceId;
    if (sharedId == null) return;
    await _repo().leaveSpace(sharedId);
    await _local.linkShared(local.id, null);
    await load();
  }

  // ── المصاريف ────────────────────────────────────────────────────

  /// يضيف مصروفاً محلياً ويرفعه للخادم فوراً لو المساحة مرتبطة —
  /// معرّفات الأعضاء بالحمولة السحابية هي معرّفات `shared_space_members`،
  /// فنترجمها من معرّف العضو المحلي عبر ربط بالاسم عند الرفع الأول.
  Future<void> pushExpense(Space local, SpaceExpense expense) async {
    final sharedId = local.sharedSpaceId;
    final repo = repository;
    if (sharedId == null || repo == null) return;
    final remoteMembers = _state.members(sharedId);
    String? remoteIdFor(String localMemberId) {
      final localMember = local.memberById(localMemberId);
      if (localMember == null) return null;
      return remoteMembers.where((item) => item.displayName == localMember.name).firstOrNull?.id;
    }

    final payers = <String, double>{};
    for (final payer in expense.payers) {
      final remoteId = remoteIdFor(payer.memberId);
      if (remoteId != null) payers[remoteId] = payer.amount;
    }
    final shares = <String, double>{};
    for (final share in expense.shares) {
      final remoteId = remoteIdFor(share.memberId);
      if (remoteId != null) shares[remoteId] = share.amount;
    }
    if (payers.isEmpty) return;
    try {
      await repo.addExpense(spaceId: sharedId, title: expense.title, amount: expense.amount, date: expense.date, category: expense.category.name, splitType: expense.splitType.name, payers: payers, shares: shares, isGift: expense.isGift, payload: {'taxAndService': expense.taxAndServiceAmount});
      await load();
    } catch (_) {
      // فشل نشر المصروف للأعضاء الآخرين مسجَّل داخل المستودع — لا يفشل
      // تسجيل المصروف نفسه محلياً ولا حركته بـ«المال».
    }
  }

  // ── الصندوق والتسوية ────────────────────────────────────────────

  Future<void> pushPotEntry(Space local, PotEntry entry) async {
    final sharedId = local.sharedSpaceId;
    final repo = repository;
    if (sharedId == null || repo == null) return;
    final localMember = local.memberById(entry.memberId);
    final remoteId = localMember == null ? null : _state.members(sharedId).where((item) => item.displayName == localMember.name).firstOrNull?.id;
    if (remoteId == null) return;
    try {
      await repo.addPotEntry(spaceId: sharedId, memberId: remoteId, type: entry.type.name, amount: entry.amount, note: entry.note, date: entry.date);
      await load();
    } catch (_) {}
  }

  Future<void> confirmSettlement({required Space local, required String fromMemberId, required String toMemberId, required double amount, String? method, String note = ''}) async {
    final sharedId = local.sharedSpaceId;
    final repo = repository;
    if (sharedId == null || repo == null) return;
    final fromRemote = _remoteIdOf(local, sharedId, fromMemberId);
    final toRemote = _remoteIdOf(local, sharedId, toMemberId);
    if (fromRemote == null || toRemote == null) return;
    try {
      await repo.confirmSettlement(spaceId: sharedId, fromMemberId: fromRemote, toMemberId: toRemote, amount: amount, method: method, note: note);
      await load();
    } catch (_) {}
  }

  String? _remoteIdOf(Space local, String sharedId, String localMemberId) {
    final localMember = local.memberById(localMemberId);
    if (localMember == null) return null;
    return _state.members(sharedId).where((item) => item.displayName == localMember.name).firstOrNull?.id;
  }

  // ── المرفقات ────────────────────────────────────────────────────

  Future<String> uploadFile(String sharedSpaceId, File file) => _repo().uploadFile(sharedSpaceId, file);
  Future<String> fileUrl(String path) => _repo().signedUrl(path);

  // ── المزامنة للنسخة المحلية ─────────────────────────────────────

  /// اسم العرض المحلي لعضو خادم — أنت باسمك المعروف محلياً، غيرك
  /// باسمه المسجَّل بالخادم.
  String _localNameOf(SharedSpaceMember member, String me) => member.userId == me ? displayName : member.displayName;

  SpaceMember _toLocalMember(SharedSpaceMember member, String me, int colorIndex) {
    final name = _localNameOf(member, me);
    return SpaceMember(
      id: newId(),
      name: name,
      initials: String.fromCharCode(name.isEmpty ? 0x3f : name.runes.first),
      colorValue: 0xFFE4EFE7 + (colorIndex * 0x010000) % 0xFFFFFF,
      userId: member.userId,
      role: member.isAdmin ? SpaceMemberRole.admin : SpaceMemberRole.member,
      joinedAt: member.joinedAt,
    );
  }

  Future<void> _syncLocal(SharedSpaceState remote) async {
    final me = uid;
    if (me == null) return;
    for (final shared in remote.spaces) {
      try {
        var local = _local.bySharedId(shared.id);
        final members = remote.members(shared.id);
        if (local == null) {
          local = await _local.importShared(
            sharedId: shared.id,
            name: shared.name,
            kind: SpaceKind.values.where((item) => item.name == shared.kind).firstOrNull ?? SpaceKind.other,
            mode: SpaceMode.values.where((item) => item.name == shared.mode).firstOrNull ?? SpaceMode.splitAndSettle,
            startDate: shared.startDate,
            endDate: shared.endDate,
            budget: shared.budget,
            members: [for (final (index, member) in members.indexed) _toLocalMember(member, me, index)],
          );
        } else {
          // أعضاء جدد انضموا بعد الإنشاء المحلي — نضيفهم بلا لمس الموجودين.
          final existingNames = local.members.map((item) => item.name).toSet();
          final newMembers = members.where((item) => !existingNames.contains(_localNameOf(item, me))).toList();
          if (newMembers.isNotEmpty) {
            final updated = local.copyWith(members: [...local.members, for (final member in newMembers) _toLocalMember(member, me, local.members.length)]);
            await _ref.read(spaceControllerProvider.notifier).updateSpace(updated);
            local = updated;
          }
        }
        // مزامنة المصاريف/الصندوق/التسويات الأساسية تجري هون فقط لو
        // احتجنا لعرضها بلا اعتماد على شاشة السحابة مباشرة — v1 تعرض
        // من `SharedSpaceState` مباشرة بالشاشات، فلا حاجة لنسخ كل صف
        // لنموذج `Space` محلي بهالمرحلة.
      } catch (error, stackTrace) {
        reportSyncFailure('SharedSpaceController._syncLocal ${shared.id}', error, stackTrace);
      }
    }
  }
}
